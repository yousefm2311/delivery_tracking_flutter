import 'package:flutter/material.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';

class HeroBackgroundPainter extends CustomPainter {
  const HeroBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF7FAFB), Color(0xFFEAF1F3)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final tealWash = Paint()
      ..color = AppColors.teal.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 32);
    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.68),
      92,
      tealWash,
    );

    final amberWash = Paint()
      ..color = AppColors.orange.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36);
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.22),
      86,
      amberWash,
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.62)
      ..strokeWidth = 2;
    for (var x = -40.0; x < size.width + 40; x += 84) {
      canvas.drawLine(Offset(x, 0), Offset(x + 70, size.height), gridPaint);
    }
    for (var y = 52.0; y < size.height; y += 72) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant HeroBackgroundPainter oldDelegate) => false;
}
