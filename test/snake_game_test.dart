import 'dart:math';

import 'package:ai_chatbot/models/snake_game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tick moves head forward along the current direction', () {
    final game = SnakeGame(rows: 10, cols: 10, random: Random(0));
    final initialHead = game.head;
    game.tick();
    expect(game.head, Point(initialHead.x, initialHead.y + 1));
    expect(game.isGameOver, isFalse);
  });

  test('snake grows and score increases when eating food', () {
    final game = SnakeGame(rows: 10, cols: 10, random: Random(0));
    _moveHeadToFood(game);
    expect(game.score, 1);
    expect(game.snake.length, 4);
  });

  test('game ends when the snake hits the border', () {
    final game = SnakeGame(rows: 3, cols: 3, random: Random(1));
    expect(game.isGameOver, isFalse);
    game.tick();
    expect(game.isGameOver, isTrue);
  });

  test('game ends when the snake collides with its body after growing', () {
    final game = SnakeGame(rows: 10, cols: 10, random: Random(0));
    _moveHeadToFood(game);
    expect(game.score, 1);
    _forceSelfCollision(game);
    expect(game.isGameOver, isTrue);
  });

  test('food is never placed on the snake', () {
    final game = SnakeGame(rows: 6, cols: 6, random: Random(2));
    for (var i = 0; i < 10 && !game.isGameOver; i++) {
      expect(game.snake.contains(game.food), isFalse);
      _moveHeadToFood(game);
    }
  });
}

void _moveHeadToFood(SnakeGame game) {
  final target = game.food;
  while (game.head.x != target.x && !game.isGameOver) {
    final direction = game.head.x < target.x ? SnakeDirection.down : SnakeDirection.up;
    game.changeDirection(direction);
    game.tick();
  }
  while (game.head.y != target.y && !game.isGameOver) {
    final direction = game.head.y < target.y ? SnakeDirection.right : SnakeDirection.left;
    game.changeDirection(direction);
    game.tick();
  }
}

void _forceSelfCollision(SnakeGame game) {
  game.changeDirection(SnakeDirection.down);
  game.tick();
  game.changeDirection(SnakeDirection.left);
  game.tick();
  game.changeDirection(SnakeDirection.up);
  game.tick();
  game.changeDirection(SnakeDirection.right);
  game.tick();
}
