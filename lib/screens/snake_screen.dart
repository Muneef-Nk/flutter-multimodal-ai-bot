import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/snake_game.dart';

const int _gridRows = 20;
const int _gridCols = 20;
const Duration _tickDuration = Duration(milliseconds: 200);

class SnakeScreen extends StatefulWidget {
  const SnakeScreen({super.key});

  @override
  State<SnakeScreen> createState() => _SnakeScreenState();
}

class _SnakeScreenState extends State<SnakeScreen> {
  late final FocusNode _focusNode;
  late SnakeGame _game;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _game = SnakeGame(
      rows: _gridRows,
      cols: _gridCols,
      random: Random(),
    );
    _startTicker();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(_tickDuration, (_) {
      setState(() {
        _game.tick();
      });
    });
  }

  void _handleKey(RawKeyEvent event) {
    if (event is! RawKeyDownEvent) return;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      _updateDirection(SnakeDirection.up);
    } else if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      _updateDirection(SnakeDirection.down);
    } else if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _updateDirection(SnakeDirection.left);
    } else if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      _updateDirection(SnakeDirection.right);
    }
  }

  void _updateDirection(SnakeDirection direction) {
    setState(() {
      _game.changeDirection(direction);
    });
  }

  void _restartGame() {
    setState(() {
      _game.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classic Snake'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
      ),
      body: RawKeyboardListener(
        focusNode: _focusNode,
        onKey: _handleKey,
        autofocus: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStatusRow(theme),
              const SizedBox(height: 12),
              Expanded(child: _buildPlayArea(theme)),
              const SizedBox(height: 16),
              _buildControls(theme),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Use arrow keys or on-screen buttons to steer.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow(ThemeData theme) {
    final statusText = _game.isGameOver ? 'Game over' : 'Snake in play';
    final statusColor = _game.isGameOver ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Score ${_game.score}', style: theme.textTheme.titleMedium),
        Text(statusText, style: theme.textTheme.bodyMedium?.copyWith(color: statusColor)),
        FilledButton.icon(
          icon: const Icon(Icons.restart_alt),
          label: const Text('Restart'),
          onPressed: _restartGame,
        )
      ],
    );
  }

  Widget _buildPlayArea(ThemeData theme) {
    return AspectRatio(
      aspectRatio: _gridCols / _gridRows,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(8),
        child: CustomPaint(
          painter: SnakePainter(
            snake: _game.snake,
            food: _game.food,
            rows: _gridRows,
            cols: _gridCols,
            snakeColor: theme.colorScheme.primary,
            foodColor: theme.colorScheme.secondary,
            gridColor: theme.colorScheme.outlineVariant,
            backgroundColor: theme.colorScheme.surface,
          ),
        ),
      ),
    );
  }

  Widget _controlButton(IconData icon, VoidCallback onTap) {
    return SizedBox(
      width: 58,
      height: 58,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(shape: const CircleBorder()),
        child: Icon(icon),
      ),
    );
  }

  Widget _buildControls(ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _controlButton(Icons.arrow_drop_up, () => _updateDirection(SnakeDirection.up)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _controlButton(Icons.arrow_left, () => _updateDirection(SnakeDirection.left)),
            const SizedBox(width: 16),
            _controlButton(Icons.refresh, _restartGame),
            const SizedBox(width: 16),
            _controlButton(Icons.arrow_right, () => _updateDirection(SnakeDirection.right)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _controlButton(Icons.arrow_drop_down, () => _updateDirection(SnakeDirection.down)),
          ],
        ),
      ],
    );
  }
}

class SnakePainter extends CustomPainter {
  final List<Point<int>> snake;
  final Point<int> food;
  final int rows;
  final int cols;
  final Color snakeColor;
  final Color foodColor;
  final Color gridColor;
  final Color backgroundColor;

  SnakePainter({
    required this.snake,
    required this.food,
    required this.rows,
    required this.cols,
    required this.snakeColor,
    required this.foodColor,
    required this.gridColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / cols;
    final cellHeight = size.height / rows;

    final backgroundPaint = Paint()..color = backgroundColor;
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.4;
    for (var col = 0; col <= cols; col++) {
      final dx = col * cellWidth;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
    }
    for (var row = 0; row <= rows; row++) {
      final dy = row * cellHeight;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }

    final snakePaint = Paint()..color = snakeColor;
    for (final segment in snake) {
      final rect = Rect.fromLTWH(
        segment.y * cellWidth,
        segment.x * cellHeight,
        cellWidth,
        cellHeight,
      );
      final inset = min(cellWidth, cellHeight) * 0.1;
      final segmentRect = rect.deflate(inset);
      canvas.drawRRect(RRect.fromRectAndRadius(segmentRect, Radius.circular(inset * 0.5)), snakePaint);
    }

    final foodPaint = Paint()..color = foodColor;
    final foodRect = Rect.fromLTWH(
      food.y * cellWidth,
      food.x * cellHeight,
      cellWidth,
      cellHeight,
    ).deflate(min(cellWidth, cellHeight) * 0.15);
    canvas.drawOval(foodRect, foodPaint);
  }

  @override
  bool shouldRepaint(covariant SnakePainter oldDelegate) {
    return oldDelegate.snake != snake || oldDelegate.food != food;
  }
}
