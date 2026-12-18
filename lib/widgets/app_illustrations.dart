import 'dart:math' as math;
import 'package:flutter/material.dart';

enum IllustrationType { shop, clipboard, empty }

class AppIllustration extends StatelessWidget {
  final IllustrationType type;
  final double size;

  const AppIllustration({super.key, required this.type, this.size = 140});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _IllustrationPainter(type)),
      ),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  final IllustrationType type;

  _IllustrationPainter(this.type);

  // Illustration colors.
  static const green = Color(0xFF267454);
  static const mint = Color(0xFFCBE7D4);
  static const cream = Color(0xFFFFF6DF);
  static const gold = Color(0xFFF2BD68);
  static const orange = Color(0xFFDA9255);
  static const teal = Color(0xFF80C1AF);

  // FIX: Renamed paint() to _createPaint()
  // to avoid conflict with CustomPainter.paint().
  Paint _createPaint(Color color) {
    return Paint()
      ..color = color
      ..isAntiAlias = true;
  }

  // Draw rounded rectangles.
  void rounded(
    Canvas canvas,
    double x,
    double y,
    double width,
    double height,
    double radius,
    Color color,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, width, height),
        Radius.circular(radius),
      ),
      _createPaint(color),
    );
  }

  // Draw lines.
  void line(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color, [
    double width = 3,
  ]) {
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = color
        ..isAntiAlias = true
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  // Draw check marks.
  void check(Canvas canvas, double x, double y, Color color) {
    final path = Path()
      ..moveTo(x, y)
      ..lineTo(x + 5, y + 5)
      ..lineTo(x + 14, y - 5);

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..isAntiAlias = true
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  // Main CustomPainter method.
  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 160, size.height / 160);

    canvas.save();

    canvas.translate(
      (size.width - 160 * scale) / 2,
      (size.height - 160 * scale) / 2,
    );

    canvas.scale(scale);

    // Background circle.
    canvas.drawCircle(
      const Offset(80, 80),
      70,
      _createPaint(mint.withValues(alpha: 0.65)),
    );

    switch (type) {
      case IllustrationType.shop:
        drawShop(canvas);
        break;

      case IllustrationType.clipboard:
        drawClipboard(canvas);
        break;

      case IllustrationType.empty:
        drawEmpty(canvas);
        break;
    }

    canvas.restore();
  }

  // ==========================================
  // SHOP ILLUSTRATION
  // ==========================================

  void drawShop(Canvas canvas) {
    // Ground shadow.
    canvas.drawOval(
      const Rect.fromLTWH(15, 137, 130, 12),
      _createPaint(const Color(0xFF1B5C43).withValues(alpha: 0.2)),
    );

    // Shop building.
    rounded(canvas, 28, 58, 104, 82, 5, cream);

    // Roof.
    final roof = Path()
      ..moveTo(18, 58)
      ..lineTo(34, 28)
      ..lineTo(126, 28)
      ..lineTo(142, 58)
      ..close();

    canvas.drawPath(roof, _createPaint(gold));

    // Awning.
    const stripeWidth = 124 / 6;

    for (int i = 0; i < 6; i++) {
      final x = 18 + i * stripeWidth;

      final awning = Path()
        ..moveTo(x, 58)
        ..lineTo(x + stripeWidth, 58)
        ..lineTo(x + stripeWidth, 70)
        ..quadraticBezierTo(x + stripeWidth / 2, 84, x, 70)
        ..close();

      canvas.drawPath(awning, _createPaint(i.isEven ? orange : cream));
    }

    // Window.
    rounded(canvas, 40, 88, 36, 32, 4, teal);

    // Vertical window line.
    line(canvas, const Offset(58, 88), const Offset(58, 120), cream);

    // Horizontal window line.
    line(canvas, const Offset(40, 104), const Offset(76, 104), cream);

    // Door.
    rounded(canvas, 89, 87, 29, 53, 4, green);

    // Door handle.
    canvas.drawCircle(const Offset(111, 114), 2.5, _createPaint(gold));

    // Plant stem.
    line(canvas, const Offset(141, 140), const Offset(141, 113), green, 2);

    // Left leaf.
    canvas.drawOval(
      const Rect.fromLTWH(132, 105, 10, 22),
      _createPaint(const Color(0xFF65AA76)),
    );

    // Right leaf.
    canvas.drawOval(
      const Rect.fromLTWH(141, 99, 10, 24),
      _createPaint(const Color(0xFF87C58D)),
    );

    // Plant pot.
    rounded(canvas, 133, 131, 17, 12, 3, orange);

    // Success bubble.
    canvas.drawCircle(const Offset(132, 25), 17, _createPaint(cream));

    check(canvas, 125, 25, green);

    // Decorative star - vertical line.
    line(canvas, const Offset(12, 33), const Offset(12, 45), gold, 2);

    // Decorative star - horizontal line.
    line(canvas, const Offset(6, 39), const Offset(18, 39), gold, 2);
  }

  // ==========================================
  // CLIPBOARD ILLUSTRATION
  // ==========================================

  void drawClipboard(Canvas canvas) {
    canvas.save();

    canvas.translate(80, 80);
    canvas.rotate(-0.12);
    canvas.translate(-80, -80);

    // Clipboard outer body.
    rounded(canvas, 40, 22, 80, 120, 12, green);

    // Clipboard paper.
    rounded(canvas, 48, 32, 64, 101, 6, cream);

    // Clipboard clip.
    rounded(canvas, 62, 14, 36, 23, 7, gold);

    // Checklist items.
    for (int i = 0; i < 3; i++) {
      final y = 54.0 + i * 27;

      // Check mark.
      check(canvas, 56, y, green);

      // Primary text line.
      line(canvas, Offset(79, y), Offset(102, y), const Color(0xFFB6CCBE), 4);

      // Secondary text line.
      line(
        canvas,
        Offset(79, y + 9),
        Offset(94, y + 9),
        const Color(0xFFD6E3D8),
        3,
      );
    }

    canvas.restore();

    // Add button background.
    canvas.drawCircle(const Offset(124, 125), 21, _createPaint(gold));

    // Plus icon - horizontal line.
    line(canvas, const Offset(113, 125), const Offset(135, 125), green, 3);

    // Plus icon - vertical line.
    line(canvas, const Offset(124, 114), const Offset(124, 136), green, 3);

    // Decorative circles.
    canvas.drawCircle(const Offset(20, 46), 5, _createPaint(gold));

    canvas.drawCircle(const Offset(137, 50), 4, _createPaint(teal));
  }

  // ==========================================
  // EMPTY STATE ILLUSTRATION
  // ==========================================

  void drawEmpty(Canvas canvas) {
    // Folder background.
    rounded(canvas, 26, 73, 108, 62, 9, gold);

    // Folder tab.
    rounded(canvas, 26, 62, 43, 24, 6, gold);

    canvas.save();

    canvas.translate(80, 80);
    canvas.rotate(0.10);
    canvas.translate(-80, -80);

    // Document paper.
    rounded(canvas, 52, 21, 64, 90, 7, Colors.white);

    // Document text lines.
    for (int i = 0; i < 4; i++) {
      line(
        canvas,
        Offset(64, 38.0 + i * 13),
        Offset(102, 38.0 + i * 13),
        const Color(0xFFBBD2C4),
        4,
      );
    }

    canvas.restore();

    // Folder front.
    final folder = Path()
      ..moveTo(19, 86)
      ..lineTo(141, 86)
      ..lineTo(130, 137)
      ..quadraticBezierTo(129, 142, 122, 142)
      ..lineTo(38, 142)
      ..quadraticBezierTo(30, 142, 29, 135)
      ..close();

    canvas.drawPath(folder, _createPaint(green));

    // Plus icon background.
    canvas.drawCircle(const Offset(80, 114), 15, _createPaint(mint));

    // Plus icon - horizontal line.
    line(canvas, const Offset(72, 114), const Offset(88, 114), green);

    // Plus icon - vertical line.
    line(canvas, const Offset(80, 106), const Offset(80, 122), green);
  }

  // Repaint only when illustration type changes.
  @override
  bool shouldRepaint(covariant _IllustrationPainter oldDelegate) {
    return oldDelegate.type != type;
  }
}
