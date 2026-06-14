import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';

class VerticalDottedLinePainter extends CustomPainter {
  VerticalDottedLinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final inactivePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.17)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final activePaint = Paint()
      ..color = AppColors.orange
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    var y = 0.0;
    while (y < size.height) {
      final end = math.min(y + 2, size.height);
      canvas.drawLine(Offset(0, y), Offset(0, end), inactivePaint);
      if (y <= size.height * progress) {
        canvas.drawLine(Offset(0, y), Offset(0, end), activePaint);
      }
      y += 7;
    }
  }

  @override
  bool shouldRepaint(covariant VerticalDottedLinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
