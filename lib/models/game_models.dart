import 'package:material_ui/material_ui.dart';

enum Direction {
  up(0, -1),
  down(0, 1),
  left(-1, 0),
  right(1, 0);

  const Direction(this.dx, this.dy);
  final int dx;
  final int dy;

  bool isOpposite(Direction other) => dx == -other.dx && dy == -other.dy;
}

class GridPos {
  const GridPos(this.x, this.y);
  final int x;
  final int y;

  GridPos move(Direction dir) => GridPos(x + dir.dx, y + dir.dy);

  GridPos wrap(int cols, int rows) => GridPos(
        (x % cols + cols) % cols,
        (y % rows + rows) % rows,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is GridPos && other.x == x && other.y == y);

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x,$y)';
}

enum GameMode {
  classic(
    id: 'classic',
    title: 'Classic',
    subtitle: 'Endless retro-modern run',
    icon: Icons.all_inclusive_rounded,
    accent: Color(0xFF34D399),
  ),
  obstacles(
    id: 'obstacles',
    title: 'Obstacles',
    subtitle: '8 escalating wall arenas',
    icon: Icons.grid_view_rounded,
    accent: Color(0xFF22D3EE),
  ),
  timeAttack(
    id: 'time_attack',
    title: 'Time Attack',
    subtitle: '90s rush with combo bonuses',
    icon: Icons.timer_rounded,
    accent: Color(0xFFFACC15),
  ),
  challenge(
    id: 'challenge',
    title: 'Challenge',
    subtitle: '10 missions · Earn 3 stars',
    icon: Icons.emoji_events_rounded,
    accent: Color(0xFFFB7185),
  );

  const GameMode({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
}

enum GameStatus {
  ready,
  playing,
  paused,
  stageClear,
  gameOver,
}

enum ControlMode {
  both('Swipe + D-Pad'),
  swipe('Swipe Only'),
  dpad('D-Pad Only');

  const ControlMode(this.label);
  final String label;
}

enum SpeedTier {
  chill('Chill', 1.22),
  normal('Normal', 1.0),
  pro('Pro', 0.80);

  const SpeedTier(this.label, this.tickMultiplier);
  final String label;
  final double tickMultiplier;
}

enum FoodKind {
  apple(points: 10, coins: 1, growth: 1),
  golden(points: 35, coins: 5, growth: 2),
  timeOrb(points: 15, coins: 2, growth: 1),
  shield(points: 10, coins: 2, growth: 0),
  slowMo(points: 10, coins: 2, growth: 0),
  shrink(points: 15, coins: 2, growth: 0),
  magnet(points: 10, coins: 2, growth: 0);

  const FoodKind({
    required this.points,
    required this.coins,
    required this.growth,
  });

  final int points;
  final int coins;
  final int growth;
}

class FoodItem {
  FoodItem({
    required this.pos,
    required this.kind,
    this.remainingSeconds,
  });

  GridPos pos;
  final FoodKind kind;
  double? remainingSeconds;
}

class SnakeSkin {
  const SnakeSkin({
    required this.id,
    required this.name,
    required this.headColor,
    required this.bodyStart,
    required this.bodyEnd,
    required this.accentColor,
    required this.eyeColor,
    required this.cost,
    this.unlockHint = '',
  });

  final String id;
  final String name;
  final Color headColor;
  final Color bodyStart;
  final Color bodyEnd;
  final Color accentColor;
  final Color eyeColor;
  final int cost;
  final String unlockHint;
}

class ArenaTheme {
  const ArenaTheme({
    required this.id,
    required this.name,
    required this.boardDark,
    required this.boardLight,
    required this.gridLine,
    required this.wallFill,
    required this.wallBorder,
    required this.outerGlow,
    required this.cost,
  });

  final String id;
  final String name;
  final Color boardDark;
  final Color boardLight;
  final Color gridLine;
  final Color wallFill;
  final Color wallBorder;
  final Color outerGlow;
  final int cost;
}

class ObstacleArena {
  const ObstacleArena({
    required this.name,
    required this.targetApples,
    required this.walls,
  });

  final String name;
  final int targetApples;
  final List<GridPos> walls;
}

class ChallengeMission {
  const ChallengeMission({
    required this.id,
    required this.number,
    required this.title,
    required this.description,
    required this.targetApples,
    required this.timeLimitSeconds,
    required this.speedMs,
    required this.wrapWalls,
    required this.walls,
    required this.twoStarSecondsLeft,
    required this.threeStarSecondsLeft,
    required this.coinReward,
  });

  final String id;
  final int number;
  final String title;
  final String description;
  final int targetApples;
  final int? timeLimitSeconds;
  final int speedMs;
  final bool wrapWalls;
  final List<GridPos> walls;
  final int twoStarSecondsLeft;
  final int threeStarSecondsLeft;
  final int coinReward;
}

class Particle {
  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.radius,
    required this.life,
  }) : maxLife = life;

  double x;
  double y;
  double vx;
  double vy;
  final Color color;
  final double radius;
  double life;
  final double maxLife;

  double get alpha => (life / maxLife).clamp(0.0, 1.0);
}

class FloatingText {
  FloatingText({
    required this.text,
    required this.x,
    required this.y,
    required this.color,
    this.life = 0.9,
  }) : maxLife = life;

  final String text;
  double x;
  double y;
  final Color color;
  double life;
  final double maxLife;

  double get alpha => (life / maxLife).clamp(0.0, 1.0);
}
