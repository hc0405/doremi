import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Staff extends Component with HasGameReference {
  late Paint staffPaint;
  late Paint clefPaint;
  SpriteComponent? trebleClefSprite;
  
  // 五線譜位置和尺寸
  static double staffY = 0.0;  // 動態計算位置
  static const double staffHeight = 80.0;
  static const double lineSpacing = 20.0;

  void updateStaffPosition(double screenHeight, double buttonY) {
    // 將五線譜位置設置為按鈕上方一定距離
    staffY = buttonY - staffHeight - 40;
  }
  
  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    staffPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
      
    clefPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    
    // 嘗試載入高音譜號圖片
    try {
      final sprite = await Sprite.load('treble_clef.png');
      trebleClefSprite = SpriteComponent(
        sprite: sprite,
        size: Vector2(40, 80),
        position: Vector2(60, staffY - 10),
      );
      add(trebleClefSprite!);
    } catch (e) {
      print('無法載入高音譜號圖片: $e');
      // 如果圖片載入失敗，將使用繪製的高音譜號
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final gameSize = game.size;
    
    // 繪製五條線
    for (int i = 0; i < 5; i++) {
      final y = staffY + (i * lineSpacing);
      canvas.drawLine(
        Offset(50, y),
        Offset(gameSize.x - 50, y),
        staffPaint,
      );
    }
    
    // 如果沒有載入圖片，繪製高音譜號（簡化版本）
    if (trebleClefSprite == null) {
      _drawTrebleClef(canvas);
    }
    
    // 繪製小節線
    _drawBarLines(canvas, gameSize);
  }
  
  void _drawTrebleClef(Canvas canvas) {
    // 簡化的高音譜號繪製
    final clefPath = Path();
    
    // 高音譜號的基本形狀（簡化版）
    clefPath.moveTo(70, staffY + 60);
    clefPath.quadraticBezierTo(60, staffY + 40, 70, staffY + 20);
    clefPath.quadraticBezierTo(80, staffY, 90, staffY + 20);
    clefPath.quadraticBezierTo(85, staffY + 40, 75, staffY + 60);
    clefPath.quadraticBezierTo(70, staffY + 80, 75, staffY + 100);
    
    canvas.drawPath(clefPath, clefPaint);
    
    // 添加高音譜號的圓點
    canvas.drawCircle(
      Offset(82, staffY + 40),
      3,
      clefPaint,
    );
  }
  
  void _drawBarLines(Canvas canvas, Vector2 gameSize) {
    // 繪製小節線
    final barLineSpacing = (gameSize.x - 100) / 4;
    
    for (int i = 1; i < 4; i++) {
      final x = 50 + (i * barLineSpacing);
      canvas.drawLine(
        Offset(x, staffY),
        Offset(x, staffY + (4 * lineSpacing)),
        staffPaint,
      );
    }
  }
  
  // 獲取音符在五線譜上的Y位置
  static double getNoteYPosition(String noteName) {
    // 根據音符名稱返回在五線譜上的位置
    switch (noteName.toLowerCase()) {
      case 'c': return staffY + 100; // 下加一線
      case 'd': return staffY + 90;  // 五線譜下方
      case 'e': return staffY + 80;  // 第一線
      case 'f': return staffY + 70;  // 第一間
      case 'g': return staffY + 60;  // 第二線
      case 'a': return staffY + 50;  // 第二間
      case 'b': return staffY + 40;  // 第三線
      default: return staffY + 60;   // 預設位置
    }
  }
}
