import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:pro_snake/data/levels_and_skins.dart';
import 'package:pro_snake/game/snake_engine.dart';
import 'package:pro_snake/models/game_models.dart';

void main() {
  group('SnakeEngine core mechanics', () {
    test('moves forward and ignores immediate 180-degree reversal', () {
      final engine = SnakeEngine(mode: GameMode.classic, random: Random(1));
      final startHead = engine.snake.first;

      engine.queueDirection(Direction.left); // opposite of initial right
      engine.stepTick();

      expect(engine.direction, Direction.right);
      expect(engine.snake.first, GridPos(startHead.x + 1, startHead.y));
    });

    test('buffers rapid double turn cleanly (up then left)', () {
      final engine = SnakeEngine(mode: GameMode.classic, random: Random(2));
      final start = engine.snake.first;

      engine.queueDirection(Direction.up);
      engine.queueDirection(Direction.left);

      engine.stepTick();
      expect(engine.direction, Direction.up);
      expect(engine.snake.first, GridPos(start.x, start.y - 1));

      engine.stepTick();
      expect(engine.direction, Direction.left);
      expect(engine.snake.first, GridPos(start.x - 1, start.y - 1));
    });

    test('eating an apple grows snake, adds score, and keeps food safe', () {
      final engine = SnakeEngine(mode: GameMode.classic, random: Random(3));
      final startLen = engine.snake.length;
      final head = engine.snake.first;
      engine.mainFood = FoodItem(
        pos: GridPos(head.x + 1, head.y),
        kind: FoodKind.apple,
      );

      engine.stepTick(); // eats apple
      expect(engine.score, greaterThan(0));
      expect(engine.applesEaten, 1);
      expect(engine.mainFood, isNotNull);
      expect(engine.snake.contains(engine.mainFood!.pos), isFalse);

      engine.stepTick(); // pending growth applied
      expect(engine.snake.length, startLen + 1);
    });

    test('portal wrap mode wraps snake around border cleanly', () {
      final engine = SnakeEngine(
        mode: GameMode.classic,
        wrapClassic: true,
        random: Random(4),
      );
      engine.snake = [
        GridPos(engine.cols - 1, 5),
        GridPos(engine.cols - 2, 5),
        GridPos(engine.cols - 3, 5),
      ];
      engine.mainFood = FoodItem(pos: const GridPos(0, 0), kind: FoodKind.apple);
      engine.direction = Direction.right;

      engine.stepTick();
      expect(engine.status, GameStatus.playing);
      expect(engine.snake.first, const GridPos(0, 5));
    });

    test('walled border causes gameOver without shield, saves with shield', () {
      final engine = SnakeEngine(
        mode: GameMode.classic,
        wrapClassic: false,
        random: Random(5),
      );
      engine.snake = [
        GridPos(engine.cols - 1, 5),
        GridPos(engine.cols - 2, 5),
        GridPos(engine.cols - 3, 5),
      ];
      engine.hasShield = true;
      engine.direction = Direction.right;

      engine.stepTick();
      expect(engine.status, GameStatus.playing);
      expect(engine.hasShield, isFalse);

      // Now force crash into wall again without shield
      engine.snake = [
        GridPos(engine.cols - 1, 5),
        GridPos(engine.cols - 2, 5),
        GridPos(engine.cols - 3, 5),
      ];
      engine.direction = Direction.right;
      engine.stepTick();
      expect(engine.status, GameStatus.gameOver);
    });

    test('challenge mission clears with stars and bonus coins', () {
      final mission = kChallengeMissions.first;
      final engine = SnakeEngine(
        mode: GameMode.challenge,
        mission: mission,
        random: Random(6),
      );
      engine.stageApples = mission.targetApples - 1;
      engine.timeLeft = 45;
      final head = engine.snake.first;
      engine.mainFood = FoodItem(
        pos: GridPos(head.x + 1, head.y),
        kind: FoodKind.apple,
      );

      engine.stepTick();
      expect(engine.status, GameStatus.stageClear);
      expect(engine.earnedStars, 3);
      expect(engine.coinsEarned, greaterThan(mission.coinReward));
    });

    test('time attack game ends cleanly when timer expires', () {
      final engine = SnakeEngine(mode: GameMode.timeAttack, random: Random(7));
      engine.start();
      engine.timeLeft = 0.02;

      engine.update(0.05);
      expect(engine.status, GameStatus.gameOver);
      expect(engine.lastGameOverReason, "Time's up!");
    });
  });
}
