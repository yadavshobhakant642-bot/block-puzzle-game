import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KidsJigsawApp());
}

class KidsJigsawApp extends StatelessWidget {
  const KidsJigsawApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kids Jigsaw Puzzle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
      ),
      home: const HomeScreen(),
    );
  }
}

class PuzzleLevel {
  final int levelNumber;
  final int rows;
  final int cols;
  final String title;
  final String imageUrl;
  final bool isAsset;
  final int coinReward;

  const PuzzleLevel({
    required this.levelNumber,
    required this.rows,
    required this.cols,
    required this.title,
    required this.imageUrl,
    required this.isAsset,
    required this.coinReward,
  });

  int get totalPieces => rows * cols;
}

// बाल कृष्ण और गाय (ऑफ़लाइन asset) + प्यारे जानवर (कोई फूल नहीं)
const _kPhotoPool = [
  {'title': 'Bal Krishna & Cow', 'url': '1797690989919.png', 'asset': 'true'},
  {'title': 'Cute Cow', 'url': 'https://images.unsplash.com/photo-1546445317-29f4545e9d53?w=600', 'asset': 'false'},
  {'title': 'Happy Calf', 'url': 'https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?w=600', 'asset': 'false'},
  {'title': 'Cute Cat', 'url': 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=600', 'asset': 'false'},
  {'title': 'Happy Puppy', 'url': 'https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=600', 'asset': 'false'},
  {'title': 'Royal Tiger', 'url': 'https://images.unsplash.com/photo-1561731216-c3a4d99437d5?w=600', 'asset': 'false'},
  {'title': 'Baby Elephant', 'url': 'https://images.unsplash.com/photo-1557050543-4d5f4e07ef46?w=600', 'asset': 'false'},
  {'title': 'Golden Lion', 'url': 'https://images.unsplash.com/photo-1546182990-dffeafbe841d?w=600', 'asset': 'false'},
  {'title': 'Giant Panda', 'url': 'https://images.unsplash.com/photo-1564349683136-77e08dba1ef7?w=600', 'asset': 'false'},
  {'title': 'Cute Rabbit', 'url': 'https://images.unsplash.com/photo-1585110396000-c9ffd4e4b308?w=600', 'asset': 'false'},
  {'title': 'Peacock', 'url': 'https://images.unsplash.com/photo-1516467508483-a7212febe31a?w=600', 'asset': 'false'},
  {'title': 'Playful Monkey', 'url': 'https://images.unsplash.com/photo-1540573133985-87b6da6d54a9?w=600', 'asset': 'false'},
  {'title': 'Sweet Parrot', 'url': 'https://images.unsplash.com/photo-1552728089-57bdde30beb3?w=600', 'asset': 'false'},
  {'title': 'Gentle Deer', 'url': 'https://images.unsplash.com/photo-1484406566174-9da000fda645?w=600', 'asset': 'false'},
  {'title': 'Zebra', 'url': 'https://images.unsplash.com/photo-1501706362039-c06b2d715385?w=600', 'asset': 'false'},
  {'title': 'Giraffe', 'url': 'https://images.unsplash.com/photo-1547721064-da6cfb341d50?w=600', 'asset': 'false'},
  {'title': 'Playful Dolphin', 'url': 'https://images.unsplash.com/photo-1607153333879-c174d265f1d2?w=600', 'asset': 'false'},
  {'title': 'Koala Bear', 'url': 'https://images.unsplash.com/photo-1459262838948-3e2de6c1ec80?w=600', 'asset': 'false'},
  {'title': 'Cute Horse', 'url': 'https://images.unsplash.com/photo-1553284965-83fd3e82fa5a?w=600', 'asset': 'false'},
  {'title': 'Colorful Bird', 'url': 'https://images.unsplash.com/photo-1444464666168-49d633b86797?w=600', 'asset': 'false'},
];

// पूरे 70 लेवल्स (4 से अधिकतम 20 टुकड़े तक)
final List<PuzzleLevel> kLevels = List.generate(70, (index) {
  final levelNum = index + 1;
  int rows = 2, cols = 2, reward = 20;

  if (levelNum <= 10) {
    rows = 2; cols = 2; reward = 20;  // 4 टुकड़े
  } else if (levelNum <= 20) {
    rows = 2; cols = 3; reward = 25;  // 6 टुकड़े
  } else if (levelNum <= 30) {
    rows = 2; cols = 4; reward = 30;  // 8 टुकड़े
  } else if (levelNum <= 40) {
    rows = 3; cols = 3; reward = 35;  // 9 टुकड़े
  } else if (levelNum <= 50) {
    rows = 3; cols = 4; reward = 40;  // 12 टुकड़े
  } else if (levelNum <= 60) {
    rows = 4; cols = 4; reward = 50;  // 16 टुकड़े
  } else {
    rows = 4; cols = 5; reward = 75;  // अधिकतम 20 टुकड़े
  }

  final photo = _kPhotoPool[index % _kPhotoPool.length];
  return PuzzleLevel(
    levelNumber: levelNum,
    rows: rows,
    cols: cols,
    title: photo['title']!,
    imageUrl: photo['url']!,
    isAsset: photo['asset'] == 'true',
    coinReward: reward,
  );
});

Widget buildPuzzleImage(PuzzleLevel level, {double? width, double? height}) {
  if (level.isAsset) {
    return Image.asset(
      level.imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.indigo),
    );
  }
  return Image.network(
    level.imageUrl,
    width: width,
    height: height,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.indigo),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _coins = 50;
  int _unlockedLevel = 1;
  bool _musicOn = true;
  final AudioPlayer _bgmPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadData();
    _startMusic();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _coins = prefs.getInt('coins') ?? 50;
      _unlockedLevel = prefs.getInt('unlocked_level') ?? 1;
      _musicOn = prefs.getBool('music_on') ?? true;
    });
  }

  Future<void> _startMusic() async {
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.25);
      if (_musicOn) {
        await _bgmPlayer.play(
          UrlSource('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'),
        );
      }
    } catch (_) {}
  }

  Future<void> _toggleMusic() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _musicOn = !_musicOn);
    await prefs.setBool('music_on', _musicOn);
    if (_musicOn) {
      await _startMusic();
    } else {
      await _bgmPlayer.pause();
    }
  }

  @override
  void dispose() {
    _bgmPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF0F172A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.monetization_on, color: Colors.amber, size: 22),
                          const SizedBox(width: 6),
                          Text(
                            '$_coins',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleMusic,
                      icon: Icon(
                        _musicOn ? Icons.music_note : Icons.music_off,
                        color: _musicOn ? Colors.greenAccent : Colors.grey,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kids Jigsaw Puzzle',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const Text(
                '70 Levels • 4 to 20 Pieces • Play & Earn',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: kLevels.length,
                  itemBuilder: (context, index) {
                    final level = kLevels[index];
                    final isLocked = level.levelNumber > _unlockedLevel;

                    return GestureDetector(
                      onTap: isLocked
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Complete previous level to unlock!')),
                              );
                            }
                          : () async {
                              SystemSound.play(SystemSoundType.click);
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PuzzleGameScreen(level: level),
                                ),
                              );
                              _loadData();
                            },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white.withOpacity(0.1),
                          border: Border.all(
                            color: isLocked ? Colors.white24 : Colors.amberAccent.withOpacity(0.8),
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            buildPuzzleImage(level),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.transparent, Colors.black.withOpacity(0.85)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                            if (isLocked)
                              Container(
                                color: Colors.black54,
                                child: const Center(
                                  child: Icon(Icons.lock, color: Colors.white70, size: 42),
                                ),
                              ),
                            Positioned(
                              bottom: 10,
                              left: 10,
                              right: 10,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Level ${level.levelNumber}: ${level.title}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${level.totalPieces} Pieces',
                                        style: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
                                      ),
                                      Text(
                                        '+${level.coinReward} 🪙',
                                        style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PuzzleGameScreen extends StatefulWidget {
  final PuzzleLevel level;
  const PuzzleGameScreen({super.key, required this.level});

  @override
  State<PuzzleGameScreen> createState() => _PuzzleGameScreenState();
}

class _PuzzleGameScreenState extends State<PuzzleGameScreen> {
  late List<int> _currentOrder;
  int? _selectedIndex;
  int? _hintIndex;
  bool _isSolved = false;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _initPuzzle();
  }

  void _initPuzzle() {
    final total = widget.level.totalPieces;
    _currentOrder = List.generate(total, (i) => i);
    _currentOrder.shuffle(Random());
    if (_isOrderSolved()) {
      final temp = _currentOrder[0];
      _currentOrder[0] = _currentOrder[1];
      _currentOrder[1] = temp;
    }
    _isSolved = false;
    _selectedIndex = null;
    _hintIndex = null;
  }

  bool _isOrderSolved() {
    for (int i = 0; i < _currentOrder.length; i++) {
      if (_currentOrder[i] != i) return false;
    }
    return true;
  }

  void _onTileTap(int index) {
    if (_isSolved) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();

    setState(() {
      if (_selectedIndex == null) {
        _selectedIndex = index;
      } else if (_selectedIndex == index) {
        _selectedIndex = null;
      } else {
        final temp = _currentOrder[_selectedIndex!];
        _currentOrder[_selectedIndex!] = _currentOrder[index];
        _currentOrder[index] = temp;
        _selectedIndex = null;
        _hintIndex = null;

        if (_isOrderSolved()) {
          _onPuzzleSolved();
        }
      }
    });
  }

  Future<void> _useHint() async {
    if (_isSolved) return;
    final prefs = await SharedPreferences.getInstance();
    int coins = prefs.getInt('coins') ?? 50;
    if (coins < 10) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Need 10 coins for Hint!')),
      );
      return;
    }
    await prefs.setInt('coins', coins - 10);
    for (int i = 0; i < _currentOrder.length; i++) {
      if (_currentOrder[i] != i) {
        setState(() => _hintIndex = i);
        break;
      }
    }
  }

  Future<void> _onPuzzleSolved() async {
    setState(() => _isSolved = true);
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
    _confettiController.play();

    final prefs = await SharedPreferences.getInstance();
    int coins = prefs.getInt('coins') ?? 50;
    await prefs.setInt('coins', coins + widget.level.coinReward);

    int unlocked = prefs.getInt('unlocked_level') ?? 1;
    if (widget.level.levelNumber >= unlocked && widget.level.levelNumber < kLevels.length) {
      await prefs.setInt('unlocked_level', widget.level.levelNumber + 1);
    }
  }

  void _goToNextLevel() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        title: Text('Short Ad Break'),
        content: Text('Loading next level... (Add your AdMob ID here when ready)'),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pop(context);
      final nextIdx = widget.level.levelNumber;
      if (nextIdx < kLevels.length) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PuzzleGameScreen(level: kLevels[nextIdx]),
          ),
        );
      } else {
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.level.rows;
    final cols = widget.level.cols;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1B4B),
        title: Text('Level ${widget.level.levelNumber} (${widget.level.totalPieces} Pcs)'),
        actions: [
          TextButton.icon(
            onPressed: _useHint,
            icon: const Icon(Icons.lightbulb, color: Colors.amber),
            label: const Text('Hint (10🪙)', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Tap two pieces to swap & match the picture!',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.amber, width: 2),
                          boxShadow: const [
                            BoxShadow(color: Colors.black54, blurRadius: 6),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: buildPuzzleImage(widget.level),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: AspectRatio(
                        aspectRatio: cols / rows,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.amberAccent, width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              crossAxisSpacing: 1.5,
                              mainAxisSpacing: 1.5,
                            ),
                            itemCount: _currentOrder.length,
                            itemBuilder: (context, index) {
                              final pieceIndex = _currentOrder[index];
                              final correctRow = pieceIndex ~/ cols;
                              final correctCol = pieceIndex % cols;
                              final isSelected = _selectedIndex == index;
                              final isHint = _hintIndex == index;

                              return GestureDetector(
                                onTap: () => _onTileTap(index),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: isSelected
                                        ? Border.all(color: Colors.cyanAccent, width: 3)
                                        : isHint
                                            ? Border.all(color: Colors.amber, width: 3)
                                            : null,
                                  ),
                                  child: ClipRect(
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        return OverflowBox(
                                          maxWidth: constraints.maxWidth * cols,
                                          maxHeight: constraints.maxHeight * rows,
                                          alignment: Alignment.topLeft,
                                          child: Transform.translate(
                                            offset: Offset(
                                              -correctCol * constraints.maxWidth,
                                              -correctRow * constraints.maxHeight,
                                            ),
                                            child: buildPuzzleImage(
                                              widget.level,
                                              width: constraints.maxWidth * cols,
                                              height: constraints.maxHeight * rows,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_isSolved)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          '🎉 You Won +${widget.level.coinReward} Coins!',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.amber),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                          ),
                          onPressed: _goToNextLevel,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('NEXT LEVEL', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ),
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.amber, Colors.pink, Colors.cyan, Colors.green, Colors.purple],
            ),
          ],
        ),
      ),
    );
  }
}
