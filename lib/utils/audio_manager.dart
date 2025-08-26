import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'note.dart';

class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isMuted = false;

  bool get isMuted => _isMuted;

  void toggleMute() {
    _isMuted = !_isMuted;
  }

  Future<void> playNote(GameNote gameNote) async {
    if (_isMuted) return;

    try {
      // 根據音符類型選擇對應的音頻文件
      String audioFile = _getAudioFileName(gameNote);
      
      // 停止當前播放的音頻
      await _audioPlayer.stop();
      
      // 播放新的音頻文件
      await _audioPlayer.play(AssetSource('audio/$audioFile'));
      
      print('播放音符: ${gameNote.displayName} - $audioFile');
      
    } catch (e) {
      print('播放音頻時發生錯誤: $e');
      // 如果音頻文件不存在，回退到模擬播放
      print('播放音符: ${gameNote.displayName} (${gameNote.frequency.toStringAsFixed(2)} Hz)');
    }
  }

  String _getAudioFileName(GameNote gameNote) {
    String baseName = gameNote.note.scientificName;
    
    switch (gameNote.type) {
      case NoteType.normal:
        return '$baseName.mp3';
      case NoteType.high:
        return '${baseName}_high.mp3';
      case NoteType.low:
        return '${baseName}_low.mp3';
      case NoteType.sharp:
        return '${baseName}_sharp.mp3';
      case NoteType.flat:
        return '${baseName}_flat.mp3';
    }
  }

  Future<void> playCorrectSound() async {
    if (_isMuted) return;
    
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/correct.mp3'));
      print('播放正確音效');
    } catch (e) {
      print('播放正確音效時發生錯誤: $e');
    }
  }

  Future<void> playWrongSound() async {
    if (_isMuted) return;
    
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/wrong.mp3'));
      print('播放錯誤音效');
    } catch (e) {
      print('播放錯誤音效時發生錯誤: $e');
    }
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}

// 音頻文件生成器 - 用於創建基本的音頻文件
class AudioGenerator {
  // 生成正弦波音頻數據
  static List<double> generateSineWave(double frequency, double duration, int sampleRate) {
    final samples = (duration * sampleRate).round();
    final data = <double>[];
    
    for (int i = 0; i < samples; i++) {
      final t = i / sampleRate;
      final sample = sin(2 * pi * frequency * t);
      data.add(sample);
    }
    
    return data;
  }
}
