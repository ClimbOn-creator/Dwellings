import 'package:flutter/material.dart';

/// PACTUS brand palette with the owner’s no-yellow preference.
abstract final class PactBrand {
  static const blue = Color(0xFF0D85A1);
  static const navy = Color(0xFF102332);
  static const slate = Color(0xFF53616B);
  static const white = Color(0xFFFFFFFF);
  static const mint = Color(0xFFDCECE3);
  static const lilac = Color(0xFFDCD4F5);
  static const coral = Color(0xFFF7C6B9);
  static const blueWash = Color(0xFFE7F3F6);
  static const learningReportChartColors = [
    blue,
    Color(0xFF7765A8),
    Color(0xFF966252),
  ];
  static const learningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mint, blueWash, lilac, coral],
    stops: [0, .32, .68, 1],
  );
}
