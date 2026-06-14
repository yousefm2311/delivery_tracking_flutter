import 'package:flutter/material.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';

class MapPainter extends CustomPainter {
  MapPainter({required this.progress, required this.arrivalGlow});

  final double progress;
  final double arrivalGlow;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw solid background
    final background = Paint()..color = const Color(0xFFF1F4F6);
    canvas.drawRect(Offset.zero & size, background);

    // 2. Draw Scenic River (Water Stream crossing the city)
    final riverPaint = Paint()
      ..color = const Color(0xFF8AD1E8).withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    
    final river = Path()
      ..moveTo(-30, size.height * 0.32)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.28,
        size.width * 0.45,
        size.height * 0.58,
        size.width + 30,
        size.height * 0.52,
      );
    canvas.drawPath(river, riverPaint);

    // 3. Draw City Blocks (Buildings)
    final blockPaint = Paint()..color = const Color(0xFFE0E6EA);
    final paleOrange = Paint()
      ..color = AppColors.orange.withValues(alpha: 0.07);
    final paleGreen = Paint()
      ..color = const Color(0xFF78C59A).withValues(alpha: 0.12);

    final blocks = [
      Rect.fromLTWH(size.width * 0.08, size.height * 0.22, 72, 58),
      Rect.fromLTWH(size.width * 0.36, size.height * 0.16, 58, 34),
      Rect.fromLTWH(size.width * 0.55, size.height * 0.23, 96, 48),
      Rect.fromLTWH(size.width * 0.18, size.height * 0.46, 78, 48),
      Rect.fromLTWH(size.width * 0.48, size.height * 0.54, 72, 38),
      Rect.fromLTWH(size.width * 0.68, size.height * 0.42, 86, 55),
      Rect.fromLTWH(size.width * 0.29, size.height * 0.69, 110, 46),
      Rect.fromLTWH(size.width * 0.73, size.height * 0.70, 68, 44),
    ];
    for (var i = 0; i < blocks.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(blocks[i], const Radius.circular(4)),
        i.isEven ? blockPaint : paleOrange,
      );
    }

    // Draw larger park green block
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-20, size.height * 0.55, 130, 90),
        const Radius.circular(8),
      ),
      paleGreen,
    );

    // 4. Draw Stylized Trees (Green circular forest patches)
    _drawTreeGroup(canvas, Offset(size.width * 0.12, size.height * 0.14));
    _drawTreeGroup(canvas, Offset(size.width * 0.88, size.height * 0.52));
    _drawTreeGroup(canvas, Offset(size.width * 0.42, size.height * 0.88));

    // 5. Draw City Grid Roads
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    
    for (final x in [0.18, 0.38, 0.58, 0.78]) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * x, size.height),
        roadPaint,
      );
    }
    for (final y in [0.26, 0.46, 0.66, 0.84]) {
      canvas.drawLine(
        Offset(0, size.height * y),
        Offset(size.width, size.height * y),
        roadPaint,
      );
    }
    // Winding highway road
    canvas.drawLine(
      Offset(-20, size.height * 0.86),
      Offset(size.width * 0.28, -20),
      roadPaint..strokeWidth = 11,
    );

    // 6. Draw Delivery Route
    final route = Path()
      ..moveTo(size.width * 0.07, size.height * 0.73)
      ..cubicTo(
        size.width * 0.20,
        size.height * 0.63,
        size.width * 0.18,
        size.height * 0.49,
        size.width * 0.33,
        size.height * 0.42,
      )
      ..cubicTo(
        size.width * 0.48,
        size.height * 0.33,
        size.width * 0.55,
        size.height * 0.47,
        size.width * 0.66,
        size.height * 0.27,
      )
      ..cubicTo(
        size.width * 0.75,
        size.height * 0.10,
        size.width * 0.84,
        size.height * 0.18,
        size.width * 0.86,
        size.height * 0.08,
      );

    final metric = route.computeMetrics().first;
    
    // Draw full route dashed preview track
    final previewTrackPaint = Paint()
      ..color = AppColors.teal.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    
    var pathOffset = 0.0;
    while (pathOffset < metric.length) {
      final segment = metric.extractPath(pathOffset, pathOffset + 5);
      canvas.drawPath(segment, previewTrackPaint);
      pathOffset += 10;
    }

    // Draw active covered route track in dark solid line
    final partialRoute = metric.extractPath(0, metric.length * progress);
    final routePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(partialRoute, routePaint);

    // 7. Draw Map Markers (Pins)
    
    // Start Pin (Home)
    final startPoint = Offset(size.width * 0.07, size.height * 0.73);
    _drawMapPin(canvas, startPoint, Colors.black, Icons.home_rounded);

    // Destination Pin & GPS ripple waves
    final destPoint = Offset(size.width * 0.86, size.height * 0.08);
    
    // Live GPS ripples emitting from destination
    for (var i = 0; i < 3; i++) {
      final waveTime = (progress * 2.5 + i / 3.0) % 1.0;
      final waveRadius = 10.0 + waveTime * 28.0;
      final wavePaint = Paint()
        ..color = AppColors.teal.withValues(alpha: (1.0 - waveTime) * 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      canvas.drawCircle(destPoint, waveRadius, wavePaint);
    }
    
    // Draw Destination Flag Pin
    _drawMapPin(canvas, destPoint, AppColors.teal, Icons.flag_rounded);

    // Moving Delivery Pin
    if (progress > 0.05) {
      final tangent = metric.getTangentForOffset(metric.length * progress);
      if (tangent != null) {
        if (arrivalGlow > 0) {
          final glowPaint = Paint()
            ..color = AppColors.orange.withValues(alpha: 0.22 * arrivalGlow);
          canvas.drawCircle(tangent.position, 26 + 10 * arrivalGlow, glowPaint);
          canvas.drawCircle(
            tangent.position,
            42 + 18 * arrivalGlow,
            glowPaint
              ..color = AppColors.orange.withValues(alpha: 0.08 * arrivalGlow),
          );
        }
        
        // Add a micro bounce animation to the car marker based on motion
        final bounceOffset = Offset(0, -2 * (progress * 150 % 2.0).roundToDouble());
        _drawMapPin(
          canvas,
          tangent.position + bounceOffset,
          AppColors.orange,
          Icons.local_shipping_rounded, // shipping truck icon instead of just point marker
        );
      }
    }
  }

  void _drawMapPin(Canvas canvas, Offset center, Color color, IconData icon) {
    // Pin circle background
    final paint = Paint()..color = color;
    canvas.drawCircle(center, 17, paint);
    
    // Outer border for emphasis
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, 17, borderPaint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
          fontSize: 16,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  void _drawTreeGroup(Canvas canvas, Offset center) {
    final forestPaint = Paint()
      ..color = const Color(0xFF78C59A).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    
    // Draw overlapping circles to look like a canopy
    canvas.drawCircle(center, 9, forestPaint);
    canvas.drawCircle(center + const Offset(-6, 4), 7, forestPaint);
    canvas.drawCircle(center + const Offset(6, 4), 7, forestPaint);
    canvas.drawCircle(center + const Offset(0, -5), 6, forestPaint);
  }

  @override
  bool shouldRepaint(covariant MapPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.arrivalGlow != arrivalGlow;
  }
}
