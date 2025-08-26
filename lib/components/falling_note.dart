import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/note.dart';

enum NoteState {
  falling,
  correct,
  wrong,
  finished,
}

class FallingNote extends PositionComponent with HasGameReference {
  final GameNote gameNote;
  final double fallSpeed;
  late NoteState state;
  late Paint notePaint;
  late Paint stemPaint;
  late TextComponent noteText;
  SpriteComponent? noteSprite;

  
  // 五線譜位置
  late double staffY = 500.0;
  static const double staffHeight = 80.0;
  final int index;

  FallingNote({
    required this.gameNote,
    required Vector2 position,
    required this.staffY,
    required this.index,
    this.fallSpeed = 100.0,
  }) : super(
          position: position,
          size: Vector2(40, 30),
        ) {
    state = NoteState.falling;
    _setupPaints();
    _setupText();
    _loadNoteSprite();
  }

  void _setupPaints() {
    notePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
      
    stemPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
  }

  void _setupText() {
    noteText = TextComponent(
      text: gameNote.displayName,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.black,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    noteText.position = Vector2(size.x / 2 - 8, size.y / 2 - 6);
    // 不添加文字，只顯示音符圖形
    // add(noteText);
  }

  Future<void> _loadNoteSprite() async {
    try {
      // 嘗試載入音符圖片
      final sprite = await Sprite.load('musical_note.png');
      noteSprite = SpriteComponent(
        sprite: sprite,
        size: Vector2(90, 90),
        position: Vector2(4, 0),
      );
      add(noteSprite!);
    } catch (e) {
      print('無法載入音符圖片: $e');
      // 如果圖片載入失敗，將使用繪製的音符
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // 只有在下降狀態時才繼續移動
    if (state == NoteState.falling) {
      position.y += fallSpeed * dt;

      // 檢查是否到達五線譜
      if (position.y > staffY - 110) {
        // 音符已經通過五線譜，如果沒有被正確識別，標記為錯誤
        markAsWrong();
      }
      /*
      if (position.y >= staffY && position.y <= staffY ) {
        // 音符在五線譜範圍內，等待用戶輸入
      } else if (position.y > staffY ) {
        // 音符已經通過五線譜，如果沒有被正確識別，標記為錯誤
        markAsWrong();
      }*/
    }
    
    // 如果音符已經完成並且超出螢幕，移除它
    if (state == NoteState.finished && position.y > game.size.y + 50) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    // 如果有載入圖片，使用圖片顯示
    if (noteSprite != null) {
      // 根據狀態改變圖片顏色
      Color tintColor;
      switch (state) {
        case NoteState.falling:
          tintColor = Colors.black;
          break;
        case NoteState.correct:
          tintColor = Colors.black;
          break;
        case NoteState.wrong:
          tintColor = Colors.red;
          break;
        case NoteState.finished:
          tintColor = Colors.grey;
          break;
      }
      
      // 應用顏色濾鏡到圖片
      noteSprite!.paint = Paint()
        ..colorFilter = ColorFilter.mode(tintColor, BlendMode.srcATop);
    } else {
      // 如果沒有圖片，使用繪製的音符
      _renderDrawnNote(canvas);
    }

    super.render(canvas);
  }

  void _renderDrawnNote(Canvas canvas) {
    // 根據狀態改變顏色
    Color noteColor;
    switch (state) {
      case NoteState.falling:
        noteColor = Colors.black;
        break;
      case NoteState.correct:
        noteColor = Colors.black;
        break;
      case NoteState.wrong:
        noteColor = Colors.red;
        break;
      case NoteState.finished:
        noteColor = Colors.grey;
        break;
    }

    // 創建新的 Paint 對象確保顏色正確應用
    final noteHeadPaint = Paint()
      ..color = noteColor
      ..style = PaintingStyle.fill;

    final noteStemPaint = Paint()
      ..color = noteColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    // 繪製音符頭部（橢圓形）- 調整位置和大小
    canvas.drawOval(
      Rect.fromLTWH(8, 12, 24, 16),
      noteHeadPaint,
    );

    // 繪製音符桿
    canvas.drawLine(
      const Offset(30, 12),
      const Offset(30, -8),
      noteStemPaint,
    );
  }

  void markAsCorrect() {
    if (state == NoteState.falling) {
      state = NoteState.correct;
      // 讓音符移動到五線譜上對應的正確位置
      final correctY = _getNotePositionOnStaff();
      if (position.y < correctY) {
        position.y = correctY;
        // 根據螢幕寬度動態計算最大可放音符數量
        final maxNotesPerRow = (game.size.x / 50).floor();
        if ((index + 1) * 50 > game.size.x) {
          // 超過畫面寬度，清除所有五線譜上的音符，重置 index
          game.children.whereType<FallingNote>().where((note) => note != this).toList().forEach((note) {
            note.removeFromParent();
          });
          // 這裡需要重置 totalNotes，建議由遊戲主類管理
        }
        position.x = (index % maxNotesPerRow) * 50 + 50;
      }
      // 設置一個計時器，讓音符在五線譜上停留一段時間後變為完成狀態
      Timer(2.0, onTick: () {
        state = NoteState.finished;
      }).start();
    }
  }

  void markAsWrong() {
    if (state == NoteState.falling) {
      state = NoteState.wrong;
      // 讓音符移動到五線譜上對應的正確位置
      final correctY = _getNotePositionOnStaff();
      if (position.y < correctY) {
        position.y = correctY;
        // 根據螢幕寬度動態計算最大可放音符數量
        final maxNotesPerRow = ((game.size.x-60 ) / 50).floor();
        final currentIndex = index % maxNotesPerRow;
        if (currentIndex == 0) {
          // 超過畫面寬度，清除所有五線譜上的音符，重置 index
          game.children.whereType<FallingNote>().where((note) => note != this).toList().forEach((note) {
            note.removeFromParent();
          });
          // 這裡需要重置 totalNotes，建議由遊戲主類管理
        }
        position.x = (index % maxNotesPerRow) * 50 + 50;
      }
      // 設置一個計時器，讓音符在五線譜上停留一段時間後變為完成狀態
      Timer(2.0, onTick: () {
        state = NoteState.finished;
      }).start();
    }
  }

  // 根據音符類型獲取在五線譜上的正確位置
  double _getNotePositionOnStaff() {
    const lineSpacing = 20.0;
    
    // 根據音符名稱決定位置
    switch (gameNote.note.scientificName.toLowerCase()) {
      case 'c': // Do
        if (gameNote.type == NoteType.low) {
          return staffY + 24; // 下加一線
        } else if (gameNote.type == NoteType.high) {
          return staffY - 46; // 第三間
        } else {
          return staffY + 24; // 下加一線
        }
      case 'd': // Re
        if (gameNote.type == NoteType.low) {
          return staffY + 14; // 五線譜下方間
        } else if (gameNote.type == NoteType.high) {
          return staffY - 56; // 上加一間
        } else {
          return staffY + 14; // 五線譜下方間
        }
      case 'e': // Mi
        if (gameNote.type == NoteType.low) {
          return staffY + 4 ; // 第一線
        } else if (gameNote.type == NoteType.high) {
          return staffY - 66; // 第五線
        } else {
          return staffY + 4; // 第一線
        }
      case 'f': // Fa
        if (gameNote.type == NoteType.low) {
          return staffY - 6; // 第一間
        } else if (gameNote.type == NoteType.high) {
          return staffY - 76; // 第四間
        } else {
          return staffY - 6; // 第一間
        }
      case 'g': // Sol
        if (gameNote.type == NoteType.low) {
          return staffY - 16; // 第二線
        } else if (gameNote.type == NoteType.high) {
          return staffY - 86; // 第四線
        } else {
          return staffY - 16; // 第二線
        }
      case 'a': // La
        if (gameNote.type == NoteType.low) {
          return staffY - 26; // 第二間
        } else if (gameNote.type == NoteType.high) {
          return staffY - 96; // 第三間
        } else {
          return staffY - 26; // 第二間
        }
      case 'b': // Si
        if (gameNote.type == NoteType.low) {
          return staffY -36; // 第三線
        } else if (gameNote.type == NoteType.high) {
          return staffY - 106; // 第三線
        } else {
          return staffY -36; // 第三線
        }
      default:
        return staffY + 60; // 預設位置
    }
  }

  bool get isInStaffArea {
    return position.y >= staffY && position.y <= staffY + staffHeight;
  }

  bool get hasPassedStaff {
    return position.y > staffY + staffHeight;
  }
}
