import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';
import 'package:delivery_tracking_flutter/widgets/graphics/parcel_graphic.dart';

class PackedScannerGraphic extends StatelessWidget {
  const PackedScannerGraphic({
    super.key,
    required this.progress,
    required this.scannerPulse,
  });

  final double progress;
  final double scannerPulse;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: PackedScannerPainter(
        progress: progress,
        scannerPulse: scannerPulse,
      ),
    );
  }
}

class PackedScannerPainter extends CustomPainter {
  PackedScannerPainter({required this.progress, required this.scannerPulse});

  final double progress;
  final double scannerPulse;

  @override
  void paint(Canvas canvas, Size size) {
    // Conveyor belt rectangle
    final beltRect = Rect.fromLTWH(24, size.height * 0.70, size.width - 48, 28);
    final beltPaint = Paint()..color = const Color(0xFF3A3B3F);
    
    // Draw conveyor gears/wheels (adds mechanical movement details)
    final gearAngle = progress * 2 * math.pi * 3.5;
    _drawGear(canvas, Offset(beltRect.left + 38, beltRect.top + beltRect.height / 2), 11, gearAngle);
    _drawGear(canvas, Offset(size.width / 2, beltRect.top + beltRect.height / 2), 11, -gearAngle);
    _drawGear(canvas, Offset(beltRect.right - 38, beltRect.top + beltRect.height / 2), 11, gearAngle);

    // Draw conveyor body
    canvas.drawRRect(
      RRect.fromRectAndRadius(beltRect, const Radius.circular(14)),
      beltPaint,
    );

    // Chevron indicators inside the belt
    final arrowPainter = TextPainter(textDirection: TextDirection.ltr);
    final beltShift = (progress * 26) % 31;
    for (
      var x = beltRect.left + 18 - beltShift;
      x < beltRect.right - 10;
      x += 31
    ) {
      arrowPainter.text = TextSpan(
        text: String.fromCharCode(Icons.chevron_right_rounded.codePoint),
        style: TextStyle(
          fontFamily: Icons.chevron_right_rounded.fontFamily,
          package: Icons.chevron_right_rounded.fontPackage,
          color: Colors.white.withValues(alpha: 0.25),
          fontSize: 19,
        ),
      );
      arrowPainter.layout();
      arrowPainter.paint(canvas, Offset(x, beltRect.top + 4));
    }

    // Border stroke for conveyor
    final borderPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(
      RRect.fromRectAndRadius(beltRect, const Radius.circular(14)),
      borderPaint,
    );

    // Scanner beam logic
    final scannerX = size.width / 2;
    final parcelX = lerp(
      size.width * 0.23,
      size.width * 0.77,
      Curves.easeInOut.transform(progress),
    );
    final parcelY = size.height * 0.50 + math.sin(progress * math.pi * 2) * 4;
    
    final scanStrength =
        (1 - ((parcelX - scannerX).abs() / (size.width * 0.24))).clamp(
          0.0,
          1.0,
        );
    final beamAlpha = 0.10 + scannerPulse * 0.10 + scanStrength * 0.24;
    final center = Offset(scannerX, size.height * 0.46);
    
    // Laser beam triangular paint
    final beamPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.orange.withValues(alpha: beamAlpha),
              AppColors.orange.withValues(alpha: beamAlpha * 0.14),
            ],
          ).createShader(
            Rect.fromCenter(
              center: center,
              width: 70,
              height: size.height * 0.58,
            ),
          );
    final beam = Path()
      ..moveTo(center.dx - 30, 0)
      ..lineTo(center.dx + 30, 0)
      ..lineTo(center.dx + 52, size.height * 0.60)
      ..lineTo(center.dx - 52, size.height * 0.60)
      ..close();
    canvas.drawPath(beam, beamPaint);

    // Paint the 3D parcel box
    const parcel = ParcelPainter();
    canvas.save();
    canvas.translate(parcelX - 69, parcelY - 65);
    parcel.paint(canvas, const Size(138, 130));
    canvas.restore();

    // Diagnostic scan overlay on top of the parcel box
    if (scanStrength > 0.05) {
      canvas.save();
      // Translate to center of parcel
      canvas.translate(parcelX, parcelY + 8);
      
      final scanAlpha = scanStrength.clamp(0.0, 1.0);
      final pulseFactor = 0.85 + scannerPulse * 0.15;
      
      // Neon green/orange scanning target brackets [ ]
      final bracketPaint = Paint()
        ..color = AppColors.orange.withValues(alpha: scanAlpha * 0.8)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      
      final scanWidth = 54.0 * pulseFactor;
      final scanHeight = 44.0 * pulseFactor;
      
      // Top Left Bracket
      canvas.drawPath(
        Path()
          ..moveTo(-scanWidth / 2, -scanHeight / 2 + 10)
          ..lineTo(-scanWidth / 2, -scanHeight / 2)
          ..lineTo(-scanWidth / 2 + 10, -scanHeight / 2),
        bracketPaint,
      );
      // Top Right Bracket
      canvas.drawPath(
        Path()
          ..moveTo(scanWidth / 2, -scanHeight / 2 + 10)
          ..lineTo(scanWidth / 2, -scanHeight / 2)
          ..lineTo(scanWidth / 2 - 10, -scanHeight / 2),
        bracketPaint,
      );
      // Bottom Left Bracket
      canvas.drawPath(
        Path()
          ..moveTo(-scanWidth / 2, scanHeight / 2 - 10)
          ..lineTo(-scanWidth / 2, scanHeight / 2)
          ..lineTo(-scanWidth / 2 + 10, scanHeight / 2),
        bracketPaint,
      );
      // Bottom Right Bracket
      canvas.drawPath(
        Path()
          ..moveTo(scanWidth / 2, scanHeight / 2 - 10)
          ..lineTo(scanWidth / 2, scanHeight / 2)
          ..lineTo(scanWidth / 2 - 10, scanHeight / 2),
        bracketPaint,
      );

      // Glowing diagnostic grid line sweep
      final laserSweepY = -scanHeight / 2 + (scanHeight * ((progress * 8) % 1.0));
      final sweepPaint = Paint()
        ..color = AppColors.orange.withValues(alpha: scanAlpha * 0.9)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(-scanWidth / 2 + 4, laserSweepY),
        Offset(scanWidth / 2 - 4, laserSweepY),
        sweepPaint,
      );

      canvas.restore();
    }
  }

  void _drawGear(Canvas canvas, Offset center, double radius, double angle) {
    final gearPaint = Paint()
      ..color = const Color(0xFF232529)
      ..style = PaintingStyle.fill;
    
    // Draw inner wheel base
    canvas.drawCircle(center, radius, gearPaint);
    
    // Draw gear teeth teeth
    final teethCount = 8;
    final toothPaint = Paint()
      ..color = const Color(0xFF232529)
      ..style = PaintingStyle.fill;
    
    for (var i = 0; i < teethCount; i++) {
      final currentAngle = angle + (i * 2 * math.pi / teethCount);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(currentAngle);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(radius, 0),
          width: 5,
          height: 3,
        ),
        toothPaint,
      );
      canvas.restore();
    }

    // Inner hollow center
    canvas.drawCircle(
      center,
      3.5,
      Paint()..color = AppColors.panel,
    );
  }

  @override
  bool shouldRepaint(covariant PackedScannerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.scannerPulse != scannerPulse;
  }
}
