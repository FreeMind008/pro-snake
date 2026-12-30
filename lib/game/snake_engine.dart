import 'dart:collection';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/levels_and_skins.dart';
import '../models/game_models.dart';

enum GameEvent {
  eat,
  golden,
  powerup,
  shieldSave,
  levelUp,
  missionClear,
  gameOver,
}

class SnakeEngine {
  SnakeEngine({
    required this.mode,
    this.speedTier = SpeedTier.normal,
    this.wrapClassic = false,
    this.mission,
    int initialObstacleStage = 1,
    Random? random,
  })  : _rng = random ?? Random(),
        obstacleStage = initialObstacleStage {
    reset();
  }

  final GameMode mode;
  final SpeedTier speedTier;
  final bool wrapClassic;
  final ChallengeMission? mission;
  final Random _rng;

  final int cols = kGridCols;
  final int rows = kGridRows;

  // Game state
  GameStatus status = GameStatus.ready;
  int score = 0;
  int coinsEarned = 0;
  int applesEaten = 0;
  int stageApples = 0;
  int obstacleStage;
  int combo = 0;
  double comboTimer = 0.0;
  double timeLeft = 90.0;
  int earnedStars = 0;
  String? lastGameOverReason;

  // Active buffs
  bool hasShield = false;
  double slowMoTimer = 0.0;
  double magnetTimer = 0.0;
  double shieldFlashTimer = 0.0;

  // Snake segments: index 0 is head
  List<GridPos> snake = [];
  List<GridPos> prevSnake = [];
  Direction direction = Direction.right;
  final Queue<Direction> _inputQueue = Queue<Direction>();
  int _pendingGrowth = 0;

  // World items
  Set<GridPos> walls = {};
  FoodItem? mainFood;
  FoodItem? bonusFood;

  // Timers & animation
  double _moveAccumulator = 0.0;
  double moveProgress = 1.0;
  double animTime = 0.0;
  double shakeTimer = 0.0;
  double shakeIntensity = 0.0;
  int _applesSinceBonus = 0;

  // VFX
  final List<Particle> particles = [];
  final List<FloatingText> floatingTexts = [];
  final List<GameEvent> _events = [];

  List<GameEvent> drainEvents() {
    if (_events.isEmpty) return const [];
    final copy = List<GameEvent>.from(_events);
    _events.clear();
    return copy;
  }

  bool get wrapWalls {
    if (mode == GameMode.classic) return wrapClassic;
    if (mode == GameMode.challenge) return mission?.wrapWalls ?? false;
    return false;
  }

  ObstacleArena get currentArena =>
      kObstacleArenas[(obstacleStage - 1) % kObstacleArenas.length];

  String get stageLabel {
    if (mode == GameMode.challenge && mission != null) {
      return 'M${mission!.number} · ${mission!.title}';
    }
    if (mode == GameMode.obstacles) {
      return 'Stage $obstacleStage · ${currentArena.name}';
    }
    if (mode == GameMode.timeAttack) {
      return '90s Rush';
    }
    return wrapWalls ? 'Classic · Portal' : 'Classic · Walled';
  }

  int get targetApples {
    if (mode == GameMode.challenge && mission != null) {
      return mission!.targetApples;
    }
    if (mode == GameMode.obstacles) {
      return currentArena.targetApples;
    }
    return 0;
  }

  double get stepDurationSeconds {
    double baseMs;
    if (mode == GameMode.challenge && mission != null) {
      baseMs = mission!.speedMs.toDouble();
    } else if (mode == GameMode.obstacles) {
      final tierBoost = (obstacleStage - 1) * 6.0;
      baseMs = (142.0 - tierBoost - stageApples * 1.4).clamp(78.0, 150.0);
    } else if (mode == GameMode.timeAttack) {
      baseMs = (128.0 - applesEaten * 1.6).clamp(74.0, 132.0);
    } else {
      baseMs = (148.0 - applesEaten * 1.5).clamp(76.0, 152.0);
    }
    double ms = baseMs * speedTier.tickMultiplier;
    if (slowMoTimer > 0) {
      ms *= 1.48;
    }
    return (ms / 1000.0).clamp(0.06, 0.30);
  }

  void reset({bool keepScore = false, bool advanceStage = false}) {
    if (advanceStage && mode == GameMode.obstacles) {
      obstacleStage++;
    }
    if (!keepScore) {
      score = 0;
      coinsEarned = 0;
      applesEaten = 0;
      if (mode == GameMode.obstacles && !advanceStage) {
        obstacleStage = 1;
      }
    }
    stageApples = 0;
    combo = 0;
    comboTimer = 0.0;
    earnedStars = 0;
    lastGameOverReason = null;
    hasShield = false;
    slowMoTimer = 0.0;
    magnetTimer = 0.0;
    shieldFlashTimer = 0.0;
    shakeTimer = 0.0;
    _moveAccumulator = 0.0;
    moveProgress = 1.0;
    _applesSinceBonus = 0;
    _pendingGrowth = 0;
    _inputQueue.clear();
    particles.clear();
    floatingTexts.clear();
    _events.clear();

    if (mode == GameMode.timeAttack) {
      timeLeft = 90.0;
    } else if (mode == GameMode.challenge && mission?.timeLimitSeconds != null) {
      timeLeft = mission!.timeLimitSeconds!.toDouble();
    } else {
      timeLeft = 0.0;
    }

    // Load walls
    if (mode == GameMode.obstacles) {
      walls = currentArena.walls.toSet();
    } else if (mode == GameMode.challenge && mission != null) {
      walls = mission!.walls.toSet();
    } else {
      walls = {};
    }

    // Spawn snake horizontally near center
    final midY = rows ~/ 2;
    final startX = cols ~/ 2;
    snake = [
      GridPos(startX, midY),
      GridPos(startX - 1, midY),
      GridPos(startX - 2, midY),
      GridPos(startX - 3, midY),
    ];
    prevSnake = List<GridPos>.from(snake);
    direction = Direction.right;

    mainFood = null;
    bonusFood = null;
    _spawnMainFood();

    status = GameStatus.ready;
  }

  void start() {
    if (status == GameStatus.ready || status == GameStatus.paused) {
      status = GameStatus.playing;
    }
  }

  void togglePause() {
    if (status == GameStatus.playing) {
      status = GameStatus.paused;
    } else if (status == GameStatus.paused) {
      status = GameStatus.playing;
    }
  }

  void queueDirection(Direction next) {
    if (status == GameStatus.gameOver || status == GameStatus.stageClear) return;
    if (status == GameStatus.ready) {
      status = GameStatus.playing;
    }
    final lastPlanned = _inputQueue.isNotEmpty ? _inputQueue.last : direction;
    if (next == lastPlanned || next.isOpposite(lastPlanned)) return;
    if (_inputQueue.length < 2) {
      _inputQueue.add(next);
    }
  }

  void update(double dt) {
    final safeDt = dt.clamp(0.0, 0.08);
    animTime += safeDt;

    // Update particles & floating texts even on gameOver/stageClear for polish
    _updateVfx(safeDt);

    if (shakeTimer > 0) {
      shakeTimer = max(0.0, shakeTimer - safeDt);
    }
    if (shieldFlashTimer > 0) {
      shieldFlashTimer = max(0.0, shieldFlashTimer - safeDt);
    }

    if (status != GameStatus.playing) return;

    // Update timers
    if (comboTimer > 0) {
      comboTimer -= safeDt;
      if (comboTimer <= 0) {
        combo = 0;
        comboTimer = 0;
      }
    }
    if (slowMoTimer > 0) slowMoTimer = max(0.0, slowMoTimer - safeDt);
    if (magnetTimer > 0) magnetTimer = max(0.0, magnetTimer - safeDt);

    // Bonus food countdown
    if (bonusFood != null && bonusFood!.remainingSeconds != null) {
      bonusFood!.remainingSeconds = bonusFood!.remainingSeconds! - safeDt;
      if (bonusFood!.remainingSeconds! <= 0) {
        bonusFood = null;
      }
    }

    // Countdown timer in Time Attack / Challenge
    if (mode == GameMode.timeAttack ||
        (mode == GameMode.challenge && mission?.timeLimitSeconds != null)) {
      timeLeft -= safeDt;
      if (timeLeft <= 0) {
        timeLeft = 0;
        _triggerGameOver("Time's up!");
        return;
      }
    }

    // Fixed-step snake simulation with smooth interpolation
    final step = stepDurationSeconds;
    _moveAccumulator += safeDt;
    while (_moveAccumulator >= step && status == GameStatus.playing) {
      _moveAccumulator -= step;
      stepTick();
    }
    moveProgress = (_moveAccumulator / step).clamp(0.0, 1.0);
  }

  /// Advances the snake exactly one grid cell. Public for deterministic unit tests.
  void stepTick() {
    if (status == GameStatus.ready) {
      status = GameStatus.playing;
    }
    if (status != GameStatus.playing) return;

    prevSnake = List<GridPos>.from(snake);

    if (_inputQueue.isNotEmpty) {
      final candidate = _inputQueue.removeFirst();
      if (!candidate.isOpposite(direction)) {
        direction = candidate;
      }
    }

    var nextHead = snake.first.move(direction);

    // Boundary check
    final outOfBounds = nextHead.x < 0 ||
        nextHead.x >= cols ||
        nextHead.y < 0 ||
        nextHead.y >= rows;

    if (outOfBounds) {
      if (wrapWalls) {
        nextHead = nextHead.wrap(cols, rows);
      } else if (hasShield) {
        _consumeShieldAndBounce();
        return;
      } else {
        _triggerGameOver('Hit the border!');
        return;
      }
    }

    // Wall obstacle check
    if (walls.contains(nextHead)) {
      if (hasShield) {
        _consumeShieldAndBounce();
        return;
      } else {
        _triggerGameOver('Crashed into a wall!');
        return;
      }
    }

    // Self collision (ignore the tail tip if we are NOT growing this tick)
    final bodyToCheck = _pendingGrowth > 0
        ? snake
        : snake.sublist(0, max(0, snake.length - 1));
    if (bodyToCheck.contains(nextHead)) {
      if (hasShield) {
        _consumeShieldAndBounce();
        return;
      } else {
        _triggerGameOver('Bit your own tail!');
        return;
      }
    }

    // Move snake forward
    snake.insert(0, nextHead);
    if (_pendingGrowth > 0) {
      _pendingGrowth--;
    } else {
      snake.removeLast();
    }

    // Magnet gently pulls mainFood one step closer if within range
    if (magnetTimer > 0 && mainFood != null) {
      _pullFoodToward(nextHead, mainFood!);
    }

    // Check main food
    if (mainFood != null && nextHead == mainFood!.pos) {
      _consumeFood(mainFood!, isBonus: false);
      _spawnMainFood();
    }

    // Check bonus food
    if (bonusFood != null && nextHead == bonusFood!.pos) {
      final consumed = bonusFood!;
      bonusFood = null;
      _consumeFood(consumed, isBonus: true);
    }

    // Check stage/mission completion
    if (mode == GameMode.obstacles && stageApples >= currentArena.targetApples) {
      final bonus = 40 + obstacleStage * 15;
      score += bonus;
      coinsEarned += 15 + obstacleStage * 5;
      _spawnFloating('STAGE CLEAR! +$bonus', cols / 2, rows / 2 - 2, const Color(0xFFFACC15));
      _events.add(GameEvent.levelUp);
      // Automatically keep progressing into the next arena seamlessly!
      reset(keepScore: true, advanceStage: true);
      status = GameStatus.playing;
      return;
    }

    if (mode == GameMode.challenge &&
        mission != null &&
        stageApples >= mission!.targetApples) {
      status = GameStatus.stageClear;
      final rem = timeLeft.round();
      if (rem >= mission!.threeStarSecondsLeft) {
        earnedStars = 3;
      } else if (rem >= mission!.twoStarSecondsLeft) {
        earnedStars = 2;
      } else {
        earnedStars = 1;
      }
      coinsEarned += mission!.coinReward + (earnedStars - 1) * 10;
      score += rem * 5;
      _spawnBurst(nextHead.x + 0.5, nextHead.y + 0.5, const Color(0xFFFACC15), 24);
      _events.add(GameEvent.missionClear);
    }
  }

  void _consumeShieldAndBounce() {
    hasShield = false;
    shieldFlashTimer = 0.7;
    shakeTimer = 0.25;
    shakeIntensity = 6.0;
    _events.add(GameEvent.shieldSave);
    _spawnBurst(snake.first.x + 0.5, snake.first.y + 0.5, const Color(0xFF22D3EE), 18);
    _spawnFloating('SHIELD SAVED!', snake.first.x + 0.5, snake.first.y - 0.3, const Color(0xFF22D3EE));

    // Turn 90° toward the safest adjacent tile
    final candidates = Direction.values.where((d) => !d.isOpposite(direction) && d != direction).toList();
    for (final d in candidates) {
      var probe = snake.first.move(d);
      if (wrapWalls) probe = probe.wrap(cols, rows);
      final inBounds = probe.x >= 0 && probe.x < cols && probe.y >= 0 && probe.y < rows;
      if (inBounds && !walls.contains(probe) && !snake.contains(probe)) {
        direction = d;
        _inputQueue.clear();
        return;
      }
    }
    // If both perpendicular cells are blocked, try reversing onto open neighbor safely
    final back = Direction.values.firstWhere((d) => d.isOpposite(direction));
    direction = back;
    _inputQueue.clear();
  }

  void _consumeFood(FoodItem item, {required bool isBonus}) {
    final kind = item.kind;
    applesEaten++;
    if (kind == FoodKind.apple || kind == FoodKind.golden || kind == FoodKind.timeOrb) {
      stageApples++;
    }

    // Combo logic
    if (comboTimer > 0) {
      combo = min(8, combo + 1);
    } else {
      combo = 1;
    }
    comboTimer = 4.2;

    final mult = combo >= 5 ? 3 : (combo >= 3 ? 2 : 1);
    final pts = kind.points * mult;
    score += pts;
    coinsEarned += kind.coins;
    _pendingGrowth += kind.growth;

    final cx = item.pos.x + 0.5;
    final cy = item.pos.y + 0.5;

    switch (kind) {
      case FoodKind.apple:
        _events.add(GameEvent.eat);
        _spawnBurst(cx, cy, const Color(0xFFFB7185), 10);
        _spawnFloating(
          mult > 1 ? '+$pts  x$mult' : '+$pts',
          cx,
          cy - 0.3,
          mult > 1 ? const Color(0xFFFACC15) : const Color(0xFFF8FAFC),
        );
      case FoodKind.golden:
        _events.add(GameEvent.golden);
        _spawnBurst(cx, cy, const Color(0xFFFACC15), 20);
        _spawnFloating('GOLD +$pts!', cx, cy - 0.3, const Color(0xFFFACC15));
        shakeTimer = 0.12;
        shakeIntensity = 3.0;
      case FoodKind.timeOrb:
        timeLeft += 5.0;
        _events.add(GameEvent.powerup);
        _spawnBurst(cx, cy, const Color(0xFF22D3EE), 16);
        _spawnFloating('+5s  +$pts', cx, cy - 0.3, const Color(0xFF22D3EE));
      case FoodKind.shield:
        hasShield = true;
        _events.add(GameEvent.powerup);
        _spawnBurst(cx, cy, const Color(0xFF38BDF8), 16);
        _spawnFloating('SHIELD ON', cx, cy - 0.3, const Color(0xFF38BDF8));
      case FoodKind.slowMo:
        slowMoTimer = 6.5;
        _events.add(GameEvent.powerup);
        _spawnBurst(cx, cy, const Color(0xFFA78BFA), 16);
        _spawnFloating('SLOW-MO', cx, cy - 0.3, const Color(0xFFA78BFA));
      case FoodKind.shrink:
        final trim = min(3, max(0, snake.length - 4));
        for (int i = 0; i < trim; i++) {
          snake.removeLast();
        }
        _events.add(GameEvent.powerup);
        _spawnBurst(cx, cy, const Color(0xFF34D399), 16);
        _spawnFloating('SHRINK -$trim', cx, cy - 0.3, const Color(0xFF34D399));
      case FoodKind.magnet:
        magnetTimer = 7.0;
        _events.add(GameEvent.powerup);
        _spawnBurst(cx, cy, const Color(0xFFF472B6), 16);
        _spawnFloating('MAGNET!', cx, cy - 0.3, const Color(0xFFF472B6));
    }

    if (!isBonus) {
      _applesSinceBonus++;
      if (bonusFood == null && _applesSinceBonus >= 4) {
        _applesSinceBonus = 0;
        _spawnBonusFood();
      }
    }
  }

  void _pullFoodToward(GridPos head, FoodItem food) {
    final dx = head.x - food.pos.x;
    final dy = head.y - food.pos.y;
    final dist = dx.abs() + dy.abs();
    if (dist <= 1 || dist > 5) return;

    GridPos candidate;
    if (dx.abs() >= dy.abs()) {
      candidate = GridPos(food.pos.x + dx.sign, food.pos.y);
    } else {
      candidate = GridPos(food.pos.x, food.pos.y + dy.sign);
    }
    if (!walls.contains(candidate) && !snake.sublist(1).contains(candidate)) {
      food.pos = candidate;
    }
  }

  void _triggerGameOver(String reason) {
    status = GameStatus.gameOver;
    lastGameOverReason = reason;
    shakeTimer = 0.35;
    shakeIntensity = 8.0;
    _spawnBurst(snake.first.x + 0.5, snake.first.y + 0.5, const Color(0xFFFB7185), 24);
    _events.add(GameEvent.gameOver);
  }

  GridPos? _pickFreeCell() {
    final occupied = <GridPos>{
      ...snake,
      ...walls,
      if (mainFood != null) mainFood!.pos,
      if (bonusFood != null) bonusFood!.pos,
    };
    final free = <GridPos>[];
    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < cols; x++) {
        final p = GridPos(x, y);
        if (!occupied.contains(p)) free.add(p);
      }
    }
    if (free.isEmpty) return null;
    return free[_rng.nextInt(free.length)];
  }

  void _spawnMainFood() {
    final pos = _pickFreeCell();
    if (pos == null) return;
    mainFood = FoodItem(pos: pos, kind: FoodKind.apple);
  }

  void _spawnBonusFood() {
    final pos = _pickFreeCell();
    if (pos == null) return;
    final pool = <FoodKind>[
      FoodKind.golden,
      FoodKind.shield,
      FoodKind.slowMo,
      FoodKind.magnet,
      if (snake.length >= 8) FoodKind.shrink,
      if (mode == GameMode.timeAttack) ...[FoodKind.timeOrb, FoodKind.timeOrb],
    ];
    final kind = pool[_rng.nextInt(pool.length)];
    bonusFood = FoodItem(pos: pos, kind: kind, remainingSeconds: 9.0);
  }

  void _spawnBurst(double x, double y, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final speed = 1.6 + _rng.nextDouble() * 4.4;
      particles.add(
        Particle(
          x: x,
          y: y,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed,
          color: color,
          radius: 0.08 + _rng.nextDouble() * 0.14,
          life: 0.35 + _rng.nextDouble() * 0.35,
        ),
      );
    }
  }

  void _spawnFloating(String text, double x, double y, Color color) {
    floatingTexts.add(FloatingText(text: text, x: x, y: y, color: color));
  }

  void _updateVfx(double dt) {
    for (int i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.life -= dt;
      if (p.life <= 0) {
        particles.removeAt(i);
        continue;
      }
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vx *= 0.94;
      p.vy *= 0.94;
    }

    for (int i = floatingTexts.length - 1; i >= 0; i--) {
      final ft = floatingTexts[i];
      ft.life -= dt;
      if (ft.life <= 0) {
        floatingTexts.removeAt(i);
        continue;
      }
      ft.y -= 1.45 * dt;
    }
  }
}
