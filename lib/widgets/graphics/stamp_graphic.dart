import 'package:flutter/material.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';
import 'package:delivery_tracking_flutter/widgets/graphics/parcel_graphic.dart';

class StampedParcelGraphic extends StatelessWidget {
  const StampedParcelGraphic({
    super.key,
    required this.stampLabel,
    required this.progress,
  });

  final String stampLabel;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final safeProgress = progress.clamp(0.0, 1.0);
    // Use Curves.elasticOut for a premium, bouncy stamping impact
    final drop = Curves.elasticOut.transform(safeProgress);
    final parcelSettle = Curves.easeOut.transform(safeProgress);

    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: Offset(0, 9 - parcelSettle * 7),
          child: const SizedBox(
            width: 152,
            height: 136,
            child: ParcelGraphic(),
          ),
        ),
        Opacity(
          opacity: safeProgress,
          child: Transform.translate(
            offset: Offset(0, -76 + 76 * drop),
            child: Transform.rotate(
              angle: -0.16 + (1 - drop) * 0.22,
              child: SizedBox(
                width: 168,
                height: 62,
                child: StampGraphic(label: stampLabel),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class StampGraphic extends StatelessWidget {
  const StampGraphic({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: StampPainter(label: label));
  }
}

class StampPainter extends CustomPainter {
  StampPainter({required this.label});

  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final stampRect = Rect.fromLTWH(5, 8, size.width - 10, size.height - 16);
    final stampPaint = Paint()
      ..color = AppColors.orange.withValues(alpha: 0.68)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(
      RRect.fromRectAndRadius(stampRect, const Radius.circular(3)),
      stampPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(stampRect.deflate(6), const Radius.circular(2)),
      stampPaint..strokeWidth = 1.4,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Color(0xCCF47B20),
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: stampRect.width - 12);
    textPainter.paint(
      canvas,
      Offset(
        stampRect.center.dx - textPainter.width / 2,
        stampRect.center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant StampPainter oldDelegate) {
    return oldDelegate.label != label;
  }
}
