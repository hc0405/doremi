import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../utils/note.dart';

class NoteButton extends PositionComponent with HasGameReference, TapCallbacks {
  final Note note;
  final VoidCallback onPressed;
  late Paint buttonPaint;
  late Paint borderPaint;
  late TextComponent noteText;
  bool isPressed = false;
  late Color baseColor;
  
  NoteButton({
    required this.note,
    required this.onPressed,
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
        ) {
    _setupColors();
    _setupPaints();
    _setupText();
  }

  void _setupColors() {
    // 為每個音符設置不同的淡色
    switch (note) {
      case Note.doNote: // Do
        baseColor = Colors.red.shade100;
        break;
      case Note.re: // Re
        baseColor = Colors.orange.shade100;
        break;
      case Note.mi: // Mi
        baseColor = Colors.yellow.shade100;
        break;
      case Note.fa: // Fa
        baseColor = Colors.green.shade100;
        break;
      case Note.sol: // Sol
        baseColor = Colors.blue.shade100;
        break;
      case Note.la: // La
        baseColor = Colors.purple.shade100;
        break;
      case Note.si: // Si
        baseColor = Colors.pink.shade100;
        break;
      default:
        baseColor = Colors.grey.shade100;
    }
  }

  void _setupPaints() {
    buttonPaint = Paint()
      ..style = PaintingStyle.fill;
      
    borderPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
  }

  void _setupText() {
    noteText = TextComponent(
      text: note.displayName,
      textRenderer: TextPaint(

        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    // 將文字置中
    noteText.position = Vector2(
      size.x / 2 - noteText.size.x / 2,
      size.y / 2 - noteText.size.y / 2,
    );
    add(noteText);
  }

  @override
  void render(Canvas canvas) {
    // 設置顏色
    Color currentColor;
    if (isPressed) {
      // 按壓時使用更深的顏色
      currentColor = Color.lerp(baseColor, Colors.grey, 0.3)!;
    } else {
      currentColor = baseColor;
    }

    // 創建新的 Paint 對象確保顏色正確應用
    final backgroundPaint = Paint()
      ..color = currentColor
      ..style = PaintingStyle.fill;

    final borderPaintLocal = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // 繪製按鈕背景
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(8),
      ),
      backgroundPaint,
    );

    // 繪製按鈕邊框
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(8),
      ),
      borderPaintLocal,
    );

    super.render(canvas);
  }

  @override
  bool onTapDown(TapDownEvent event) {
    isPressed = true;
    onPressed();
    return true;
  }

  @override
  bool onTapUp(TapUpEvent event) {
    isPressed = false;
    return true;
  }

  @override
  bool onTapCancel(TapCancelEvent event) {
    isPressed = false;
    return true;
  }

  // 添加視覺反饋效果
  void showPressEffect() {
    isPressed = true;
    // 使用 Timer 來重置按鈕狀態
    Future.delayed(const Duration(milliseconds: 150), () {
      isPressed = false;
    });
  }
}
