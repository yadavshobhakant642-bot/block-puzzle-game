import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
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
  final int coinReward;

  const PuzzleLevel({
    required this.levelNumber,
    required this.rows,
    required this.cols,
    required this.title,
    required this.imageUrl,
    required this.coinReward,
  });

  int get totalPieces => rows * cols;
}

// 4 टुकड़ों से शुरू होकर 50 टुकड़ों तक के लेवल
const List<PuzzleLevel> kLevels = [
  PuzzleLevel(levelNumber: 1, rows: 2, cols: 2, title: 'Cute Cat', imageUrl: 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=600', coinReward: 20),
  PuzzleLevel(levelNumber: 2, rows: 2, cols: 3, title: 'Happy Puppy', imageUrl: 'https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=600', coinReward: 25),
  PuzzleLevel(levelNumber: 3, rows: 2, cols: 4, title: 'Royal Tiger', imageUrl: 'https://images.unsplash.com/photo-1561731216-c3a4d99437d5?w=600', coinReward: 30),
  PuzzleLevel(levelNumber: 4, rows: 3, cols: 3, title: 'Colorful Bird', imageUrl: 'https://images.unsplash.com/photo-1444464666168-49d633b86797?w=600', coinReward: 35),
  PuzzleLevel(levelNumber: 5, rows: 3, cols: 4, title: 'Giant Panda', imageUrl: 'https://images.unsplash.com/photo-1564349683136-77e08dba1ef7?w=600', coinReward: 40),
  PuzzleLevel(levelNumber: 6, rows: 3, cols: 5, title: 'Baby Elephant', imageUrl: 'https://images.unsplash.com/photo-1557050543-4d5f4e07ef46?w=600', coinReward: 50),
  PuzzleLevel(levelNumber: 7, rows: 4, cols: 5, title: 'Golden Lion', imageUrl: 'https://images.unsplash.com/photo-1546182990-dffeafbe841d?w=600', coinReward: 60),
  PuzzleLevel(levelNumber: 8, rows: 5, cols: 5, title: 'Beautiful Flowers', imageUrl: 'https://images.unsplash.com/photo-1490750967868-88aa4486c946?w=600', coinReward: 75),
  PuzzleLevel(levelNumber: 9, rows: 5, cols: 6, title: 'Rainbow Butterfly', imageUrl: 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600', coinReward: 90),
  PuzzleLevel(levelNumber: 10, rows: 5, cols: 10, title: 'Master Ocean', imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=600', coinReward: 150),
];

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
              // Top Bar: Title, Coins & Music Toggle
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
                '4 to 50 Pieces • Play & Earn Coins',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 16),

              // Levels Grid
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
                            Image.network(
                              level.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.indigo),
                            ),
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
                                    'Level ${level.levelNumber}:${level.title}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.
