import 'package:flutter/material.dart';

class AppTextStyles {
  static const String _fontFamily = 'OregonLDO';

  static const TextStyle heading = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 50,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  static const TextStyle subheading = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: Colors.black87,
  );

  static const TextStyle light = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w300,
    color: Colors.black,
  );
}
