import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';

class DottedLinePainter extends CustomPainter {
  DottedLinePainter({required this.progress});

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

    var x = 0.0;
    while (x < size.width) {
      final end = math.min(x + 2, size.width);
      canvas.drawLine(Offset(x, 0), Offset(end, 0), inactivePaint);
      if (x <= size.width * progress) {
        canvas.drawLine(Offset(x, 0), Offset(end, 0), activePaint);
      }
      x += 7;
    }
  }

  @override
  bool shouldRepaint(covariant DottedLinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
