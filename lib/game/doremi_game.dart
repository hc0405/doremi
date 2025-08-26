import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../components/falling_note.dart';
import '../components/staff.dart';
import '../components/note_button.dart';
import '../components/restart_button.dart';
import '../utils/note.dart';
import '../utils/audio_manager.dart';
import 'dart:ui' as ui;

class DoReMiGame extends FlameGame with HasCollisionDetection {
  late Staff staff;
  late List<NoteButton> noteButtons;
  late AudioManager audioManager;
  late TextComponent scoreText;
  late TextComponent levelText;
  
  // 遊戲狀態
  int score = 0;
  int level = 1;
  int correctAnswers = 0;
  int totalNotes = 0;
  
  // 音符生成
  late Timer noteSpawnTimer;
  final Random random = Random();
  FallingNote? currentNote;
  
  // 遊戲設定
  double noteSpawnInterval = 3.0; // 音符生成間隔（秒）
  double noteFallSpeed = 80.0;    // 音符下降速度
  
  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    // 初始化音頻管理器
    audioManager = AudioManager();
    
    // 設置背景顏色
    camera.viewfinder.visibleGameSize = size;
    
    // 創建音符按鈕
    _createNoteButtons();
    
    // 添加五線譜
    staff = Staff();
    // 動態設置五線譜位置，根據按鈕位置調整
    double buttonY = size.y - 100;
    staff.updateStaffPosition(size.y, buttonY);
    add(staff);
    
    // 創建UI元素
    _createUI();
    
    // 開始生成音符
    _startNoteSpawning();
  }
  
  void _createNoteButtons() {
    noteButtons = [];
    final buttonWidth = (size.x - 100) / 7;
    final buttonHeight = 60.0;
    final buttonY = size.y - 100;
    
    for (int i = 0; i < Note.values.length; i++) {
      final note = Note.values[i];
      final button = NoteButton(
        note: note,
        onPressed: () => _onNoteButtonPressed(note),
        position: Vector2(50 + (i * buttonWidth), buttonY),
        size: Vector2(buttonWidth - 10, buttonHeight),
      );
      noteButtons.add(button);
      add(button);
    }
  }
  /*
  String _getLocalizedString(BuildContext? context, String zh, String en) {
    if (context == null) {
      return en;
    }
    final locale = Localizations.localeOf(context);
    if (locale.languageCode == 'zh') {
      return zh;
    } else {
      return en;
    }
  }
*/

  String _getLocalizedString(String zh, String en) {
    final locale = ui.window.locale;
    if (locale.languageCode == 'zh') {
      return zh;
    } else {
      return en;
    }
  }


  void _createUI() {
    // 分數顯示
    scoreText = TextComponent(
      text: _getLocalizedString( '分數: $score', 'Score: $score'),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      position: Vector2(20, 50),
    );
    add(scoreText);
    
    // 關卡顯示
    levelText = TextComponent(
      text: _getLocalizedString('關卡: $level', 'Level: $level'),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      position: Vector2(20, 80),
    );
    add(levelText);
    
    // 遊戲標題
    /*
    final titleText = TextComponent(
      text: _getLocalizedString(null, '音符捕手', 'Note Catcher'),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.blue,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
      position: Vector2(size.x / 2 - 120, 20),
    );
    add(titleText);
    */
    // 重新開始按鈕
    final restartButton = NoteButton(
      note: Note.doNote, // 這裡用 Do 音符作為示例
      position: Vector2(size.x - 120, 60),
      size: Vector2(100, 40),
      onPressed: _restartGame,
    );
    // 替換按鈕文字為「重新開始」
    restartButton.noteText.text = _getLocalizedString('重新開始', 'Restart');
    restartButton.noteText.position = Vector2(
      restartButton.size.x / 2 - restartButton.noteText.size.x / 2,
      restartButton.size.y / 2 - restartButton.noteText.size.y / 2,
    );
    add(restartButton);
  }
  
  void _startNoteSpawning() {
    noteSpawnTimer = Timer(
      noteSpawnInterval,
      onTick: _spawnNote,
      repeat: true,
    );
    noteSpawnTimer.start();
  }
  
  void _spawnNote() {
    // 如果當前還有音符在下降且還沒有被處理，不生成新的
    if (currentNote != null && 
        currentNote!.state == NoteState.falling && 
        !currentNote!.hasPassedStaff) {
      return;
    }
    
    // 根據關卡決定音符類型
    final gameNote = _generateRandomNote();
    
    // 在螢幕上方隨機位置生成音符
    final x = 150 + random.nextDouble() * (size.x - 300);
    currentNote = FallingNote(
      gameNote: gameNote,
      position: Vector2(x, -50),
      staffY: Staff.staffY,
      index: totalNotes,
      fallSpeed: noteFallSpeed,
    );
    
    add(currentNote!);
    
    // 播放音符聲音
    audioManager.playNote(gameNote);
    
    totalNotes++;
  }
  
  GameNote _generateRandomNote() {
    final note = Note.values[random.nextInt(Note.values.length)];
    //final note = Note.values[2];
    // 根據關卡增加難度
    NoteType noteType = NoteType.normal;
   //noteType = NoteType.high;
    if (level >= 2) {
      // 第2關開始可能出現高音和低音
      final typeChance = random.nextDouble();
      if (typeChance < 0.2) {
        noteType = NoteType.high;
      } else if (typeChance < 0.4) {
        noteType = NoteType.low;
      }
    }
    
    if (level >= 3) {
      // 第3關開始可能出現升降音
      final typeChance = random.nextDouble();
      if (typeChance < 0.3) {
        noteType = NoteType.high;
      } else if (typeChance < 0.6) {
        noteType = NoteType.low;
      }
    }
    
    return GameNote(note: note, type: noteType);
  }
  
  void _onNoteButtonPressed(Note pressedNote) {
    if (currentNote == null || currentNote!.state != NoteState.falling) {
      return;
    }
    
    // 檢查答案是否正確
    final isCorrect = currentNote!.gameNote.note == pressedNote;
    
    if (isCorrect) {
      currentNote!.markAsCorrect();
      score += 10;
      correctAnswers++;
      audioManager.playCorrectSound();
      
      // 檢查是否可以升級
      if (correctAnswers >= 10) {
        _levelUp();
      }
    } else {
      currentNote!.markAsWrong();
      audioManager.playWrongSound();
    }
    
    // 更新UI
    _updateUI();
    
    // 給按鈕添加視覺反饋
    final buttonIndex = pressedNote.noteIndex;
    if (buttonIndex < noteButtons.length) {
      noteButtons[buttonIndex].showPressEffect();
    }
  }
  
  void _levelUp() {
    level++;
    correctAnswers = 0;
    
    // 清除當前音符
    if (currentNote != null) {
      currentNote!.removeFromParent();
      currentNote = null;
    }
    
    // 清除所有五線譜上的音符
    children.whereType<FallingNote>().toList().forEach((note) {
      note.removeFromParent();
    });
    
    // 增加難度
    noteSpawnInterval = max(1.0, noteSpawnInterval - 0.2);
    noteFallSpeed += 20;
    
    // 重新設置計時器
    noteSpawnTimer.stop();
    noteSpawnTimer = Timer(
      noteSpawnInterval,
      onTick: _spawnNote,
      repeat: true,
    );
    noteSpawnTimer.start();
    
    // 顯示升級訊息
    _showLevelUpMessage();
  }
  
  void _showLevelUpMessage() {
    final levelUpText = TextComponent(
      text: '升級到第 $level 關！',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.green,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      position: Vector2(size.x / 2 - 80, size.y / 2),
    );
    
    add(levelUpText);
    
    // 3秒後移除訊息
    Timer(3.0, onTick: () {
      levelUpText.removeFromParent();
    }).start();
  }
  
  void _updateUI() {
    scoreText.text = _getLocalizedString('分數: $score', 'Score: $score');
    levelText.text = _getLocalizedString('關卡: $level', 'Level: $level');
  }
  
  void _restartGame() {
    // 重置遊戲狀態
    score = 0;
    level = 1;
    correctAnswers = 0;
    totalNotes = 0;
    
    // 重置遊戲設定
    noteSpawnInterval = 3.0;
    noteFallSpeed = 80.0;
    
    // 移除當前音符
    if (currentNote != null) {
      currentNote!.removeFromParent();
      currentNote = null;
    }
    
    // 移除所有掉落的音符
    children.whereType<FallingNote>().forEach((note) {
      note.removeFromParent();
    });
    
    // 重新設置計時器
    noteSpawnTimer.stop();
    noteSpawnTimer = Timer(
      noteSpawnInterval,
      onTick: _spawnNote,
      repeat: true,
    );
    noteSpawnTimer.start();
    
    // 更新UI
    _updateUI();
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    noteSpawnTimer.update(dt);
  }
  
  @override
  void render(Canvas canvas) {
    // 繪製背景
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = Colors.lightBlue.shade50,
    );
    
    super.render(canvas);
  }
}
