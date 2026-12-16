import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The four-colour Google mark, drawn so the sign-in button needs no asset.
class GoogleGlyph extends StatelessWidget {
  const GoogleGlyph({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleGlyphPainter()),
    );
  }
}

class _GoogleGlyphPainter extends CustomPainter {
  static const Color _blue = Color(0xFF4285F4);
  static const Color _green = Color(0xFF34A853);
  static const Color _yellow = Color(0xFFFBBC05);
  static const Color _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double stroke = size.width * 0.26;
    final double radius = (size.width - stroke) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    const double deg = math.pi / 180;
    canvas.drawArc(rect, -62 * deg, 66 * deg, false, arc(_blue));
    canvas.drawArc(rect, 4 * deg, 74 * deg, false, arc(_green));
    canvas.drawArc(rect, 78 * deg, 92 * deg, false, arc(_yellow));
    canvas.drawArc(rect, 170 * deg, 128 * deg, false, arc(_red));

    final Paint bar = Paint()..color = _blue;
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx - radius * 0.05,
        center.dy - stroke / 2,
        radius + stroke / 2,
        stroke,
      ),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
