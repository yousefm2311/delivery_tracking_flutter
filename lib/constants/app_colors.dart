import 'package:flutter/material.dart';

class AppColors {
  static const panel = Color(0xFF101419);
  static const surface = Color(0xFF171D24);
  static const surfaceSoft = Color(0xFF202832);
  static const orange = Color(0xFFFF8A3D);
  static const teal = Color(0xFF35D0BA);
  static const muted = Color(0xFF8A929D);
}

Color statusAccent(String status) {
  return switch (status) {
    'Transit' || 'Arriving' || 'Delivered' => AppColors.teal,
    _ => AppColors.orange,
  };
}

double lerp(double begin, double end, double progress) {
  return begin + (end - begin) * progress;
}
