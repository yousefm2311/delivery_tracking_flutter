import 'package:flutter/material.dart';

class ParcelGraphic extends StatelessWidget {
  const ParcelGraphic({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: ParcelPainter());
  }
}

class ParcelPainter extends CustomPainter {
  const ParcelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 8);
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size.height * 0.31),
        width: size.width * 0.56,
        height: 15,
      ),
      shadowPaint,
    );

    final frontPaint = Paint()..color = const Color(0xFFC88D3F);
    final sidePaint = Paint()..color = const Color(0xFFAA6F2C);
    final topPaint = Paint()..color = const Color(0xFFE0B06B);
    final tapePaint = Paint()..color = const Color(0xFFF4D8A4);
    final edgePaint = Paint()
      ..color = const Color(0xFF8F5A25).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final front = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx - 5, center.dy + 9),
        width: size.width * 0.37,
        height: size.height * 0.42,
      ),
      const Radius.circular(4),
    );
    final side = Path()
      ..moveTo(front.right, front.top + 4)
      ..lineTo(front.right + size.width * 0.16, front.top - size.height * 0.08)
      ..lineTo(
        front.right + size.width * 0.16,
        front.bottom - size.height * 0.08,
      )
      ..lineTo(front.right, front.bottom - 2)
      ..close();
    final top = Path()
      ..moveTo(front.left + 2, front.top)
      ..lineTo(front.right, front.top + 4)
      ..lineTo(front.right + size.width * 0.16, front.top - size.height * 0.08)
      ..lineTo(front.left + size.width * 0.17, front.top - size.height * 0.10)
      ..close();

    canvas.drawPath(side, sidePaint);
    canvas.drawPath(top, topPaint);
    canvas.drawRRect(front, frontPaint);
    canvas.drawPath(side, edgePaint);
    canvas.drawPath(top, edgePaint);
    canvas.drawRRect(front, edgePaint);

    final tapeX = front.left + front.width * 0.47;
    canvas.drawRect(
      Rect.fromLTWH(tapeX, front.top + 2, front.width * 0.18, front.height - 4),
      tapePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(tapeX + front.width * 0.18, front.top + 2)
        ..lineTo(
          tapeX + front.width * 0.18 + size.width * 0.13,
          front.top - size.height * 0.07,
        )
        ..lineTo(
          tapeX + front.width * 0.18 + size.width * 0.13,
          front.top + size.height * 0.08,
        )
        ..lineTo(tapeX + front.width * 0.18, front.top + size.height * 0.16)
        ..close(),
      tapePaint..color = const Color(0xFFECC789),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          front.left + 8,
          front.top + 10,
          front.width * 0.26,
          front.height * 0.22,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFF1D7A3),
    );
  }

  @override
  bool shouldRepaint(covariant ParcelPainter oldDelegate) => false;
}
