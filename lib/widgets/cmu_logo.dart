import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CmuFindItLogo extends StatelessWidget {
  final double height;
  final bool stacked;
  final bool markOnly;

  const CmuFindItLogo({
    super.key,
    this.height = 36,
    this.stacked = false,
    this.markOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: stacked ? height * 1.4 : height * 1.35,
      height: stacked ? height * 0.95 : height,
      child: CustomPaint(painter: _VolcanoPinPainter()),
    );

    if (markOnly) return mark;

    final wordmark = RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: stacked ? 28 : 19,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.3,
        ),
        children: const [
          TextSpan(text: 'CMU ', style: TextStyle(color: Color(0xFF1A7A2E))),
          TextSpan(text: 'FindIt', style: TextStyle(color: AppColors.gold)),
        ],
      ),
    );

    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(height: 8),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 8),
        wordmark,
      ],
    );
  }
}

class _VolcanoPinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final mountainPaint = Paint()
      ..color = const Color(0xFF157A29)
      ..style = PaintingStyle.fill;

    final ridgePaint = Paint()
      ..color = const Color(0xFF0E4F1B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round;

    final mountain = Path()
      ..moveTo(w * 0.04, h * 0.94)
      ..lineTo(w * 0.25, h * 0.72)
      ..lineTo(w * 0.42, h * 0.42)
      ..lineTo(w * 0.58, h * 0.42)
      ..lineTo(w * 0.75, h * 0.70)
      ..lineTo(w * 0.96, h * 0.94)
      ..close();
    canvas.drawPath(mountain, mountainPaint);

    canvas.drawLine(Offset(w * 0.48, h * 0.48), Offset(w * 0.34, h * 0.88), ridgePaint);
    canvas.drawLine(Offset(w * 0.52, h * 0.50), Offset(w * 0.66, h * 0.88), ridgePaint);

    final pinPaint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.fill;

    final cx = w * 0.50;
    final cy = h * 0.20;
    final r = h * 0.14;

    final pinPath = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..moveTo(cx - r * 0.82, cy + r * 0.45)
      ..lineTo(cx, h * 0.42)
      ..lineTo(cx + r * 0.82, cy + r * 0.45)
      ..close();
    canvas.drawPath(pinPath, pinPaint);

    final holePaint = Paint()
      ..color = AppColors.darkGreen
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), r * 0.42, holePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
