import 'dart:math';

enum SnakeDirection { up, down, left, right }

extension on SnakeDirection {
  Point<int> get vector {
    switch (this) {
      case SnakeDirection.up:
        return const Point(-1, 0);
      case SnakeDirection.down:
        return const Point(1, 0);
      case SnakeDirection.left:
        return const Point(0, -1);
      case SnakeDirection.right:
        return const Point(0, 1);
    }
  }

  bool isOpposite(SnakeDirection other) {
    return (this == SnakeDirection.up && other == SnakeDirection.down) ||
        (this == SnakeDirection.down && other == SnakeDirection.up) ||
        (this == SnakeDirection.left && other == SnakeDirection.right) ||
        (this == SnakeDirection.right && other == SnakeDirection.left);
  }
}

class SnakeGame {
  final int rows;
  final int cols;
  final Random random;

  late List<Point<int>> _snake;
  late Point<int> _food;
  late SnakeDirection _direction;
  late int _score;
  late bool _gameOver;

  SnakeGame({
    this.rows = 20,
    this.cols = 20,
    Random? random,
  }) : random = random ?? Random() {
    reset();
  }

  List<Point<int>> get snake => List.unmodifiable(_snake);
  Point<int> get head => _snake.last;
  Point<int> get food => _food;
  SnakeDirection get direction => _direction;
  int get score => _score;
  bool get isGameOver => _gameOver;

  void reset() {
    _direction = SnakeDirection.right;
    final startRow = rows ~/ 2;
    final centerCol = cols ~/ 2;
    _snake = [
      Point(startRow, centerCol - 1),
      Point(startRow, centerCol),
      Point(startRow, centerCol + 1),
    ];
    _score = 0;
    _gameOver = false;
    _placeFood();
  }

  void tick() {
    if (_gameOver) return;
    final offset = _direction.vector;
    final nextHead = Point(head.x + offset.x, head.y + offset.y);
    if (nextHead.x < 0 || nextHead.x >= rows || nextHead.y < 0 || nextHead.y >= cols) {
      _gameOver = true;
      return;
    }

    final willGrow = nextHead == _food;
    final collisionCandidates = willGrow ? _snake : _snake.sublist(1);
    if (collisionCandidates.contains(nextHead)) {
      _gameOver = true;
      return;
    }

    _snake.add(nextHead);
    if (willGrow) {
      _score += 1;
      _placeFood();
    } else {
      _snake.removeAt(0);
    }
  }

  void changeDirection(SnakeDirection newDirection) {
    if (newDirection == _direction || newDirection.isOpposite(_direction)) {
      return;
    }
    _direction = newDirection;
  }

  void _placeFood() {
    if (_snake.length >= rows * cols) {
      _gameOver = true;
      return;
    }

    while (true) {
      final candidate = Point(random.nextInt(rows), random.nextInt(cols));
      if (!_snake.contains(candidate)) {
        _food = candidate;
        return;
      }
    }
  }
}
