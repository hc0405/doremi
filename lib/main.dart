import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/doremi_game.dart';
import 'dart:ui' as ui;

void main() {
  runApp(const DoReMiApp());
}

class DoReMiApp extends StatefulWidget {
  const DoReMiApp({super.key});

  @override
  State<DoReMiApp> createState() => _DoReMiAppState();
}

class _DoReMiAppState extends State<DoReMiApp> {
  bool _started = false;
  late DoReMiGame game;

  @override
  void initState() {
    super.initState();
    game = DoReMiGame();
  }

  void _startGame() {
    setState(() {
      _started = true;
    });
  }

  String _getLocalizedString(BuildContext context, String zh, String en) {
    final locale = ui.window.locale;
    if (locale.languageCode == 'zh') {
      return zh;
    } else {
      return en;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _getLocalizedString(context, '音符捕手', 'Note Catcher'),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: _started
            ? GameWidget<DoReMiGame>.controlled(gameFactory: () => game)
            : StartPage(
                onStart: _startGame,
                title: _getLocalizedString(context, '音符捕手', 'Note Catcher'),
                startText: _getLocalizedString(context, '開始', 'Start'),
              ),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class StartPage extends StatelessWidget {
  final VoidCallback onStart;
  final String title;
  final String startText;

  const StartPage({
    super.key,
    required this.onStart,
    required this.title,
    required this.startText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.lightBlue.shade50,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                textStyle: const TextStyle(fontSize: 24),
              ),
              child: Text(startText),
            ),
          ],
        ),
      ),
    );
  }
}
