import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const BlockPuzzleApp());
}

class BlockPuzzleApp extends StatelessWidget {
  const BlockPuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Block Puzzle 8x8',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121826),
      ),
      home: const GameScreen(),
    );
  }
}

class BlockPiece {
  final List<List<int>> shape;
  final Color color;
  bool placed;

  BlockPiece({required this.shape, required this.color, this.placed = false});
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int gridSize = 8;
  late List<List<Color?>> board;
  List<BlockPiece?> tray = [];
  int score = 0;
  int highScore = 0;
  int? hoverRow;
  int? hoverCol;
  BlockPiece? draggingPiece;
  bool isGameOver = false;

  final Random _random = Random();

  final List<List<List<int>>> _shapes = [
    [[1]],
    [[1, 1]],
    [[1], [1]],
    [[1, 1, 1]],
    [[1], [1], [1]],
    [[1, 1], [1, 1]],
    [[1, 0], [1, 0], [1, 1]],
    [[1, 1, 1], [0, 1, 0]],
    [[1, 1, 1, 1]],
    [[1], [1], [1], [1]],
    [[1, 1, 0], [0, 1, 1]],
    [[1, 1, 1], [1, 1, 1], [1, 1, 1]],
  ];

  final List<Color> _colors = [
    const Color(0xFF38BDF8), // Sky Blue
    const Color(0xFFF43F5E), // Rose
    const Color(0xFF10B981), // Emerald
    const Color(0xFFF59E0B), // Amber
    const Color(0xFFA855F7), // Purple
    const Color(0xFFEC4899), // Pink
  ];

  @override
  void initState() {
    super.initState();
    _loadHighScore();
    _startNewGame();
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      highScore = prefs.getInt('high_score') ?? 0;
    });
  }

  Future<void> _saveHighScore() async {
    if (score > highScore) {
      highScore = score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('high_score', highScore);
    }
  }

  void _startNewGame() {
    setState(() {
      board = List.generate(gridSize, (_) => List.filled(gridSize, null));
      score = 0;
      isGameOver = false;
      _refillTray();
    });
  }

  void _refillTray() {
    tray = List.generate(3, (_) {
      final shape = _shapes[_random.nextInt(_shapes.length)];
      final color = _colors[_random.nextInt(_colors.length)];
      return BlockPiece(shape: shape, color: color);
    });
    _checkGameOver();
  }

  bool _canPlace(BlockPiece piece, int startRow, int startCol) {
    for (int r = 0; r < piece.shape.length; r++) {
      for (int c = 0; c < piece.shape[r].length; c++) {
        if (piece.shape[r][c] == 1) {
          int tr = startRow + r;
          int tc = startCol + c;
          if (tr < 0 || tr >= gridSize || tc < 0 || tc >= gridSize || board[tr][tc] != null) {
            return false;
          }
        }
      }
    }
    return true;
  }

  void _placePiece(int trayIndex, int startRow, int startCol) {
    final piece = tray[trayIndex];
    if (piece == null || !_canPlace(piece, startRow, startCol)) return;

    HapticFeedback.lightImpact();

    int blocksPlaced = 0;
    setState(() {
      for (int r = 0; r < piece.shape.length; r++) {
        for (int c = 0; c < piece.shape[r].length; c++) {
          if (piece.shape[r][c] == 1) {
            board[startRow + r][startCol + c] = piece.color;
            blocksPlaced++;
          }
        }
      }
      score += blocksPlaced;
      tray[trayIndex] = null;
      _clearLines();

      if (tray.every((element) => element == null)) {
        _refillTray();
      } else {
        _checkGameOver();
      }
      _saveHighScore();
    });
  }

  void _clearLines() {
    List<int> fullRows = [];
    List<int> fullCols = [];

    for (int r = 0; r < gridSize; r++) {
      if (board[r].every((cell) => cell != null)) {
        fullRows.add(r);
      }
    }

    for (int c = 0; c < gridSize; c++) {
      bool full = true;
      for (int r = 0; r < gridSize; r++) {
        if (board[r][c] == null) {
          full = false;
          break;
        }
      }
      if (full) fullCols.add(c);
    }

    int clearedCount = fullRows.length + fullCols.length;
    if (clearedCount > 0) {
      HapticFeedback.mediumImpact();
      for (int r in fullRows) {
        for (int c = 0; c < gridSize; c++) {
          board[r][c] = null;
        }
      }
      for (int c in fullCols) {
        for (int r = 0; r < gridSize; r++) {
          board[r][c] = null;
        }
      }
      score += 10 * clearedCount * clearedCount;
    }
  }

  void _checkGameOver() {
    bool anyMovePossible = false;
    for (final piece in tray) {
      if (piece == null) continue;
      for (int r = 0; r < gridSize; r++) {
        for (int c = 0; c < gridSize; c++) {
          if (_canPlace(piece, r, c)) {
            anyMovePossible = true;
            break;
          }
        }
        if (anyMovePossible) break;
      }
      if (anyMovePossible) break;
    }
    if (!anyMovePossible) {
      isGameOver = true;
    }
  }

  Widget _buildPieceWidget(BlockPiece piece, double cellSize) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(piece.shape.length, (r) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(piece.shape[r].length, (c) {
            final isFilled = piece.shape[r][c] == 1;
            return Container(
              width: cellSize,
              height: cellSize,
              margin: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                color: isFilled ? piece.color : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Block Puzzle 8x8', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _startNewGame,
            tooltip: 'New Game',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Score Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('SCORE', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text('$score', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('BEST', style: TextStyle(color: Colors.amber, fontSize: 12)),
                      Text('$highScore', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.amber)),
                    ],
                  ),
                ],
              ),
            ),

            const Spacer(),

            // 8x8 Board
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridSize,
                      crossAxisSpacing: 3,
                      mainAxisSpacing: 3,
                    ),
                    itemCount: gridSize * gridSize,
                    itemBuilder: (context, index) {
                      final r = index ~/ gridSize;
                      final c = index % gridSize;
                      final cellColor = board[r][c];

                      return DragTarget<int>(
                        onWillAcceptWithDetails: (details) {
                          final piece = tray[details.data];
                          if (piece != null && _canPlace(piece, r, c)) {
                            setState(() {
                              hoverRow = r;
                              hoverCol = c;
                              draggingPiece = piece;
                            });
                            return true;
                          }
                          return false;
                        },
                        onLeave: (_) {
                          setState(() {
                            hoverRow = null;
                            hoverCol = null;
                            draggingPiece = null;
                          });
                        },
                        onAcceptWithDetails: (details) {
                          _placePiece(details.data, r, c);
                          setState(() {
                            hoverRow = null;
                            hoverCol = null;
                            draggingPiece = null;
                          });
                        },
                        builder: (context, candidateData, rejectedData) {
                          Color displayColor = cellColor ?? const Color(0xFF0F172A);
                          if (hoverRow != null && hoverCol != null && draggingPiece != null) {
                            final pr = r - hoverRow!;
                            final pc = c - hoverCol!;
                            if (pr >= 0 && pr < draggingPiece!.shape.length &&
                                pc >= 0 && pc < draggingPiece!.shape[pr].length &&
                                draggingPiece!.shape[pr][pc] == 1) {
                              displayColor = draggingPiece!.color.withOpacity(0.45);
                            }
                          }
                          return Container(
                            decoration: BoxDecoration(
                              color: displayColor,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

            const Spacer(),

            // Game Over Banner
            if (isGameOver)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('No Moves Left!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ElevatedButton(
                      onPressed: _startNewGame,
                      child: const Text('Play Again'),
                    ),
                  ],
                ),
              ),

            // Bottom Tray (3 Draggable Blocks)
            Container(
              height: 120,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(3, (index) {
                  final piece = tray[index];
                  if (piece == null) return const SizedBox(width: 80);

                  return Draggable<int>(
                    data: index,
                    feedback: Material(
                      color: Colors.transparent,
                      child: Transform.translate(
                        offset: const Offset(-20, -60),
                        child: _buildPieceWidget(piece, 34),
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.25,
                      child: _buildPieceWidget(piece, 18),
                    ),
                    child: _buildPieceWidget(piece, 18),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
