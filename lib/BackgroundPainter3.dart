import 'package:flutter/cupertino.dart';

const Color pink1 = Color(0xFFE574BC);
const Color pink2 = Color(0xFFEA84C9);
const Color pink3 = Color(0xFFEF94D5);
const Color pink4 = Color(0xFFF9B4ED);

class BackgroundPainter3 extends CustomPainter {
  final Color color1;
  final Color color2;
  final Color color3;
  final Color color4;

  BackgroundPainter3({
    required this.color1,
    required this.color2,
    required this.color3,
    required this.color4,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()..color = color1;
    final paint2 = Paint()..color = color2;
    final paint3 = Paint()..color = color3;
    final paint4 = Paint()..color = color4;

    canvas.drawCircle(
      Offset(size.width * 0.2, size.height * 0.9),
      size.width * 0.9,
      paint1,
    );
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.9),
      size.width * 0.7,
      paint3,
    );
    canvas.drawCircle(
      Offset(size.width * 0.55, size.height * 1.1),
      size.width * 0.5,
      paint4,
    );
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * -0.1),
      size.width * 0.45,
      paint2,
    );
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * -0.18),
      size.width * 0.45,
      paint4,
    );
    canvas.drawCircle(
      Offset(size.width * 0.98, size.height * -0.25),
      size.width * 0.45,
      paint1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
