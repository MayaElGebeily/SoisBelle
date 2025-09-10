import 'package:flutter/cupertino.dart';

const Color pink1 = Color(0xFFE574BC);
const Color pink2 = Color(0xFFEA84C9);
const Color pink3 = Color(0xFFEF94D5);
const Color pink4 = Color(0xFFF9B4ED);
const Color gray = Color(0xFFE5E5E5);
const Color white = Color(0xFFFFFFFF);

class BackgroundPainter2 extends CustomPainter {
  final Color color1;
  final Color color2;
  final Color color3;
  final Color color4;
  final Color color5;
  final Color color6;

  BackgroundPainter2({
    required this.color1,
    required this.color2,
    required this.color3,
    required this.color4,
    required this.color5,
    required this.color6,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Use more efficient painting methods
    final paint2 = Paint()..color = color2;
    final paint3 = Paint()..color = color3;
    final paint4 = Paint()..color = color4;
    final paint6 = Paint()..color = color6;

    // Draw background circle first
    canvas.drawCircle(Offset(0, 0), size.width * 0.9, paint6);

    // Optimize circle drawing with better positioning
    final centerX = size.width / 2;
    final centerY = size.height;

    // Draw circles with optimized positioning
    canvas.drawCircle(Offset(centerX, size.height * 1.17), size.width, paint3);
    canvas.drawCircle(
      Offset(size.width * 0.2, centerY),
      size.width * 0.5,
      paint4,
    );
    canvas.drawCircle(Offset(size.width, centerY), size.width * 0.4, paint2);
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * -0.01),
      size.width * 0.45,
      paint2,
    );
    canvas.drawCircle(
      Offset(size.width, size.height * -0.15),
      size.width * 0.6,
      paint4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
