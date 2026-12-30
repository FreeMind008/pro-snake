import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../config/brand.dart';
import '../data/levels_and_skins.dart';
import '../game/snake_engine.dart';
import '../game/snake_painter.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.storage,
    required this.sound,
    required this.mode,
    this.mission,
  });

  final StorageService storage;
  final SoundService sound;
  final GameMode mode;
  final ChallengeMission? mission;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late SnakeEngine _engine;
  late Ticker _ticker;
  Duration _lastTick = Duration.zero;
  bool _resultSaved = false;
  bool _isNewBest = false;
  Offset? _dragAccum;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _createEngine(widget.mission);
    _ticker = createTicker(_onFrame)..start();
  }

  void _createEngine(ChallengeMission? mission) {
    _engine = SnakeEngine(
      mode: widget.mode,
      speedTier: widget.storage.speedTier,
      wrapClassic: widget.storage.wrapClassic,
      mission: mission,
    );
    _resultSaved = false;
    _isNewBest = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        _engine.status == GameStatus.playing) {
      setState(() => _engine.status = GameStatus.paused);
    }
  }

  void _onFrame(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 0.016
        : ((elapsed - _lastTick).inMicroseconds / 1000000.0).clamp(0.0, 0.05);
    _lastTick = elapsed;

    _engine.update(dt);
    final events = _engine.drainEvents();
    for (final ev in events) {
      switch (ev) {
        case GameEvent.eat:
          widget.sound.eat();
        case GameEvent.golden:
          widget.sound.golden();
        case GameEvent.powerup:
          widget.sound.powerup();
        case GameEvent.shieldSave:
          widget.sound.shieldSave();
        case GameEvent.levelUp:
          widget.sound.levelUp();
        case GameEvent.missionClear:
          widget.sound.missionClear();
          _saveOutcome(cleared: true);
        case GameEvent.gameOver:
          widget.sound.gameOver();
          _saveOutcome(cleared: false);
      }
    }

    if (mounted) setState(() {});
  }

  Future<void> _saveOutcome({required bool cleared}) async {
    if (_resultSaved) return;
    _resultSaved = true;

    if (cleared && _engine.mission != null) {
      await widget.storage.recordMissionClear(
        mission: _engine.mission!,
        stars: _engine.earnedStars,
        score: _engine.score,
        bonusCoins: _engine.coinsEarned,
      );
      await widget.storage.recordRun(
        mode: widget.mode,
        score: _engine.score,
        applesEaten: _engine.applesEaten,
        coinsEarned: 0,
      );
    } else {
      final isBest = await widget.storage.recordRun(
        mode: widget.mode,
        score: _engine.score,
        applesEaten: _engine.applesEaten,
        coinsEarned: _engine.coinsEarned,
        obstacleStageReached:
            widget.mode == GameMode.obstacles ? _engine.obstacleStage : null,
      );
      if (mounted) {
        setState(() => _isNewBest = isBest);
      }
    }
  }

  void _input(Direction dir) {
    _engine.queueDirection(dir);
  }

  void _restart({ChallengeMission? mission}) {
    widget.sound.tap();
    if (mission != null) {
      setState(() => _createEngine(mission));
      return;
    }
    setState(() {
      _engine.reset();
      _resultSaved = false;
      _isNewBest = false;
    });
  }

  ChallengeMission? get _nextMission {
    final m = _engine.mission;
    if (m == null) return null;
    final idx = kChallengeMissions.indexWhere((e) => e.id == m.id);
    if (idx < 0 || idx + 1 >= kChallengeMissions.length) return null;
    return kChallengeMissions[idx + 1];
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      _input(Direction.up);
    } else if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.keyS) {
      _input(Direction.down);
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.keyA) {
      _input(Direction.left);
    } else if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyD) {
      _input(Direction.right);
    } else if (key == LogicalKeyboardKey.space) {
      if (_engine.status == GameStatus.ready) {
        setState(() => _engine.start());
      } else if (_engine.status == GameStatus.playing ||
          _engine.status == GameStatus.paused) {
        setState(() => _engine.togglePause());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final skin = widget.storage.selectedSkin;
    final theme = widget.storage.selectedTheme;
    final controlMode = widget.storage.controlMode;
    final showDpad =
        controlMode == ControlMode.both || controlMode == ControlMode.dpad;
    final allowSwipe =
        controlMode == ControlMode.both || controlMode == ControlMode.swipe;

    final showTimer = widget.mode == GameMode.timeAttack ||
        (widget.mode == GameMode.challenge &&
            _engine.mission?.timeLimitSeconds != null);
    final target = _engine.targetApples;

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKey,
      child: Scaffold(
        backgroundColor: BrandConfig.bgDark,
        body: SafeArea(
          child: Column(
            children: [
              // HUD Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        widget.sound.tap();
                        Navigator.of(context).pop();
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: BrandConfig.bgCard,
                        foregroundColor: BrandConfig.textPrimary,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _engine.stageLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: widget.mode.accent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                '${_engine.score}',
                                style: const TextStyle(
                                  color: BrandConfig.textPrimary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'BEST ${widget.storage.bestScore(widget.mode)}',
                                style: const TextStyle(
                                  color: BrandConfig.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (showTimer)
                      _HudChip(
                        icon: Icons.timer_rounded,
                        color: _engine.timeLeft <= 12
                            ? BrandConfig.coral
                            : BrandConfig.gold,
                        text: '${_engine.timeLeft.ceil()}s',
                      ),
                    if (target > 0) ...[
                      const SizedBox(width: 6),
                      _HudChip(
                        icon: Icons.apple_rounded,
                        color: BrandConfig.emeraldBright,
                        text: '${_engine.stageApples}/$target',
                      ),
                    ],
                    const SizedBox(width: 6),
                    IconButton(
                      onPressed: () {
                        widget.sound.tap();
                        setState(() => _engine.togglePause());
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: BrandConfig.bgCard,
                        foregroundColor: BrandConfig.textPrimary,
                      ),
                      icon: Icon(
                        _engine.status == GameStatus.paused
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),

              // Active power-ups / combo strip
              SizedBox(
                height: 24,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      if (_engine.combo >= 3 && _engine.comboTimer > 0)
                        _BuffBadge(
                          label: _engine.combo >= 5 ? 'COMBO x3' : 'COMBO x2',
                          color: BrandConfig.gold,
                        ),
                      if (_engine.hasShield)
                        const _BuffBadge(
                          label: 'SHIELD',
                          color: BrandConfig.cyan,
                        ),
                      if (_engine.slowMoTimer > 0)
                        _BuffBadge(
                          label: 'SLOW ${_engine.slowMoTimer.ceil()}s',
                          color: const Color(0xFFA78BFA),
                        ),
                      if (_engine.magnetTimer > 0)
                        _BuffBadge(
                          label: 'MAGNET ${_engine.magnetTimer.ceil()}s',
                          color: const Color(0xFFF472B6),
                        ),
                      const Spacer(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            size: 13,
                            color: BrandConfig.gold,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '+${_engine.coinsEarned}',
                            style: const TextStyle(
                              color: BrandConfig.gold,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Game Canvas
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (_engine.status == GameStatus.ready) {
                      widget.sound.tap();
                      setState(() => _engine.start());
                    }
                  },
                  onPanStart: allowSwipe ? (_) => _dragAccum = Offset.zero : null,
                  onPanUpdate: allowSwipe
                      ? (details) {
                          _dragAccum = (_dragAccum ?? Offset.zero) + details.delta;
                          final dx = _dragAccum!.dx;
                          final dy = _dragAccum!.dy;
                          const threshold = 22.0;
                          if (dx.abs() >= threshold || dy.abs() >= threshold) {
                            if (dx.abs() > dy.abs()) {
                              _input(dx > 0 ? Direction.right : Direction.left);
                            } else {
                              _input(dy > 0 ? Direction.down : Direction.up);
                            }
                            _dragAccum = Offset.zero;
                          }
                        }
                      : null,
                  onPanEnd: allowSwipe ? (_) => _dragAccum = null : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: SnakeBoardPainter(
                            engine: _engine,
                            skin: skin,
                            theme: theme,
                          ),
                        ),
                        if (_engine.status == GameStatus.ready)
                          _OverlayCard(
                            title: widget.mode == GameMode.challenge &&
                                    _engine.mission != null
                                ? 'Mission ${_engine.mission!.number}'
                                : widget.mode.title,
                            subtitle: widget.mode == GameMode.challenge &&
                                    _engine.mission != null
                                ? _engine.mission!.description
                                : 'Swipe or tap the arrows to begin',
                            badge: BrandConfig.brandBadge,
                            accent: widget.mode.accent,
                            primaryLabel: 'TAP TO START',
                            onPrimary: () {
                              widget.sound.tap();
                              setState(() => _engine.start());
                            },
                          ),
                        if (_engine.status == GameStatus.paused)
                          _OverlayCard(
                            title: 'PAUSED',
                            subtitle: 'Score: ${_engine.score}',
                            badge: BrandConfig.brandBadge,
                            accent: BrandConfig.cyan,
                            primaryLabel: 'RESUME',
                            onPrimary: () {
                              widget.sound.tap();
                              setState(() => _engine.togglePause());
                            },
                            secondaryLabel: 'RESTART',
                            onSecondary: _restart,
                          ),
                        if (_engine.status == GameStatus.stageClear)
                          _StageClearOverlay(
                            mission: _engine.mission!,
                            stars: _engine.earnedStars,
                            score: _engine.score,
                            coinsEarned: _engine.coinsEarned,
                            hasNext: _nextMission != null,
                            onNext: () {
                              final next = _nextMission;
                              if (next != null) _restart(mission: next);
                            },
                            onReplay: () => _restart(mission: _engine.mission),
                            onExit: () => Navigator.of(context).pop(),
                          ),
                        if (_engine.status == GameStatus.gameOver)
                          _GameOverOverlay(
                            reason: _engine.lastGameOverReason ?? 'Game Over',
                            score: _engine.score,
                            best: widget.storage.bestScore(widget.mode),
                            coinsEarned: _engine.coinsEarned,
                            isNewBest: _isNewBest,
                            onReplay: () => _restart(mission: _engine.mission),
                            onHome: () => Navigator.of(context).pop(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // Compact D-Pad for thumb control
              if (showDpad)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10, top: 2),
                  child: _DPad(onDirection: _input),
                )
              else
                const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  const _HudChip({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: BrandConfig.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _BuffBadge extends StatelessWidget {
  const _BuffBadge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _DPad extends StatelessWidget {
  const _DPad({required this.onDirection});
  final void Function(Direction) onDirection;

  @override
  Widget build(BuildContext context) {
    Widget btn(Direction dir, IconData icon) => SizedBox(
          width: 56,
          height: 46,
          child: Material(
            color: BrandConfig.bgCard.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTapDown: (_) => onDirection(dir),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: BrandConfig.border),
                ),
                child: Icon(icon, color: BrandConfig.textPrimary, size: 28),
              ),
            ),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(Direction.up, Icons.keyboard_arrow_up_rounded),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            btn(Direction.left, Icons.keyboard_arrow_left_rounded),
            const SizedBox(width: 48),
            btn(Direction.right, Icons.keyboard_arrow_right_rounded),
          ],
        ),
        const SizedBox(height: 6),
        btn(Direction.down, Icons.keyboard_arrow_down_rounded),
      ],
    );
  }
}

class _OverlayCard extends StatelessWidget {
  const _OverlayCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accent,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String subtitle;
  final String badge;
  final Color accent;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BrandConfig.bgDark.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: BrandConfig.bgCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accent.withValues(alpha: 0.45)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 24,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              badge,
              style: TextStyle(
                color: accent,
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: BrandConfig.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: BrandConfig.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onPrimary,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: const Color(0xFF06101B),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  primaryLabel,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onSecondary,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BrandConfig.textPrimary,
                    side: const BorderSide(color: BrandConfig.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(secondaryLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.reason,
    required this.score,
    required this.best,
    required this.coinsEarned,
    required this.isNewBest,
    required this.onReplay,
    required this.onHome,
  });

  final String reason;
  final int score;
  final int best;
  final int coinsEarned;
  final bool isNewBest;
  final VoidCallback onReplay;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BrandConfig.bgDark.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: BrandConfig.bgCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: (isNewBest ? BrandConfig.gold : BrandConfig.coral)
                .withValues(alpha: 0.5),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isNewBest)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: BrandConfig.gold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'NEW BEST SCORE!',
                  style: TextStyle(
                    color: Color(0xFF1F1600),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            const Text(
              'GAME OVER',
              style: TextStyle(
                color: BrandConfig.textPrimary,
                fontSize: 25,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              reason,
              style: const TextStyle(
                color: BrandConfig.textSecondary,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ResultStat(label: 'SCORE', value: '$score', color: BrandConfig.emeraldBright),
                _ResultStat(label: 'BEST', value: '$best', color: BrandConfig.cyan),
                _ResultStat(label: 'COINS', value: '+$coinsEarned', color: BrandConfig.gold),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onReplay,
                style: FilledButton.styleFrom(
                  backgroundColor: BrandConfig.emeraldBright,
                  foregroundColor: const Color(0xFF04221B),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.replay_rounded),
                label: const Text(
                  'PLAY AGAIN',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onHome,
                style: OutlinedButton.styleFrom(
                  foregroundColor: BrandConfig.textPrimary,
                  side: const BorderSide(color: BrandConfig.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('BACK TO MENU'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageClearOverlay extends StatelessWidget {
  const _StageClearOverlay({
    required this.mission,
    required this.stars,
    required this.score,
    required this.coinsEarned,
    required this.hasNext,
    required this.onNext,
    required this.onReplay,
    required this.onExit,
  });

  final ChallengeMission mission;
  final int stars;
  final int score;
  final int coinsEarned;
  final bool hasNext;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BrandConfig.bgDark.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: BrandConfig.bgCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: BrandConfig.gold.withValues(alpha: 0.55)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'MISSION COMPLETE!',
              style: TextStyle(
                color: BrandConfig.gold,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'M${mission.number} · ${mission.title}',
              style: const TextStyle(color: BrandConfig.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Icon(
                  Icons.star_rounded,
                  size: 38,
                  color: i < stars ? BrandConfig.gold : const Color(0xFF334155),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ResultStat(label: 'SCORE', value: '$score', color: BrandConfig.emeraldBright),
                _ResultStat(label: 'COINS', value: '+$coinsEarned', color: BrandConfig.gold),
              ],
            ),
            const SizedBox(height: 18),
            if (hasNext) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: BrandConfig.gold,
                    foregroundColor: const Color(0xFF1F1600),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text(
                    'NEXT MISSION',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReplay,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: BrandConfig.textPrimary,
                      side: const BorderSide(color: BrandConfig.border),
                    ),
                    child: const Text('REPLAY'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onExit,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: BrandConfig.textPrimary,
                      side: const BorderSide(color: BrandConfig.border),
                    ),
                    child: const Text('MISSIONS'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: BrandConfig.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}
