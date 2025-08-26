import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

class RestartButton extends RectangleComponent with HasGameReference, TapCallbacks {
  final VoidCallback onPressed;
  late Paint buttonPaint;
  late Paint borderPaint;
  late TextComponent buttonText;
  bool isPressed = false;
  
  RestartButton({
    required this.onPressed,
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
        ) {
    _setupPaints();
    _setupText();
  }

  void _setupPaints() {
    buttonPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;
      
    borderPaint = Paint()
      ..color = Colors.green.shade800
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
  }

  void _setupText() {
    buttonText = TextComponent(
      text: '重新開始',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    // 將文字置中
    buttonText.position = Vector2(
      size.x / 2 - 30,
      size.y / 2 - 8,
    );
    add(buttonText);
  }

  @override
  void render(Canvas canvas) {
    // 根據按壓狀態改變顏色
    if (isPressed) {
      buttonPaint.color = Colors.green.shade700;
    } else {
      buttonPaint.color = Colors.green;
    }

    // 繪製按鈕背景
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(8),
      ),
      buttonPaint,
    );

    // 繪製按鈕邊框
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(8),
      ),
      borderPaint,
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
}
