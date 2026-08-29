import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../generated/l10n.dart';

class RewardScreen extends StatefulWidget {
  final String taskTitle;

  const RewardScreen({super.key, required this.taskTitle});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  late ConfettiController _confettiController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _timer;
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 10),
    );
    _confettiController.play();
    _playMusic();

    _timer = Timer(const Duration(seconds: 6), () {
      if (mounted) {
        setState(() {
          _isVisible = false;
        });
        Timer(const Duration(milliseconds: 500), () {
          if (mounted) {
            _audioPlayer.stop();
            Navigator.of(context).pop();
          }
        });
      }
    });
  }

  void _playMusic() async {
    try {
      await _audioPlayer.play(AssetSource("audio/uraah.mp3"));
      await _audioPlayer.setVolume(0.5);
    } catch (e) {
      if (kDebugMode) {
        print("Ошибка воспроизведения аудио: $e");
      }
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.brightness == Brightness.dark
        ? Colors.white
        : Colors.black87;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedOpacity(
      opacity: _isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 30,
                gravity: 0.1,
                emissionFrequency: 0.05,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple,
                ],
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 250,
                    height: 250,
                    child: Image.asset(
                      isDark
                          ? 'assets/animations/congrats_dark.gif'
                          : 'assets/animations/congrats_light.gif',
                      gaplessPlayback: true,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    S.of(context).congrats,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Text(
                      '${S.of(context).completedTask}:\n"${widget.taskTitle}"',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: textColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    child: Text(S.of(context).continueReward),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
