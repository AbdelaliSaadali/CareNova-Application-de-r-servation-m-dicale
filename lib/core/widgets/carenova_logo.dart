import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CareNovaLogo extends StatelessWidget {
  final double size; // Total size including glow
  final double? iconSizeOverride; // Visual size of the icon inside the glow

  const CareNovaLogo({
    super.key,
    required this.size,
    this.iconSizeOverride,
  });

  @override
  Widget build(BuildContext context) {
    final double iconSize = iconSizeOverride ?? (size * 0.55);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CareNovaLogoPainter(
          totalSize: size,
          iconSize: iconSize,
        ),
      ),
    );
  }
}

class _CareNovaLogoPainter extends CustomPainter {
  final double totalSize;
  final double iconSize;

  _CareNovaLogoPainter({
    required this.totalSize,
    required this.iconSize,
  });

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final center = Offset(canvasSize.width / 2, canvasSize.height / 2);

    // 1. Draw outer soft radial glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.primaryTeal.withValues(alpha: 0.18),
          AppColors.primaryTeal.withValues(alpha: 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(
        Rect.fromCircle(center: center, radius: totalSize / 2),
      );

    canvas.drawCircle(center, totalSize / 2, glowPaint);

    // 2. Draw inner ring
    final ringRadius = iconSize / 2;
    final ringPaint = Paint()
      ..color = const Color(0xFFD9DEDD).withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0; // Proportional to size

    canvas.drawCircle(center, ringRadius, ringPaint);

    // 3. Draw cross arms (rounded medical cross)
    // The cross is perfectly centered. Cross arms span about 60% of the inner ring.
    final crossLength = ringRadius * 1.1; 
    final crossStrokeWidth = iconSize * 0.16; // Visual proportion matching ~9px for 62px icon
    final crossPaint = Paint()
      ..color = AppColors.primaryTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = crossStrokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw horizontal arm
    canvas.drawLine(
      Offset(center.dx - crossLength / 2, center.dy),
      Offset(center.dx + crossLength / 2, center.dy),
      crossPaint,
    );

    // Draw vertical arm
    canvas.drawLine(
      Offset(center.dx, center.dy - crossLength / 2),
      Offset(center.dx, center.dy + crossLength / 2),
      crossPaint,
    );

    // 4. Draw central dot/circle
    // In reference images, there's a central dot/circle at the intersection
    final centerDotRadius = crossStrokeWidth * 0.7;
    
    // Fill with background color to mask intersection
    final centerFillPaint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, centerDotRadius, centerFillPaint);

    // Stroke the central dot/ring
    final centerRingPaint = Paint()
      ..color = AppColors.primaryTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, centerDotRadius, centerRingPaint);
  }

  @override
  bool shouldRepaint(covariant _CareNovaLogoPainter oldDelegate) {
    return oldDelegate.totalSize != totalSize || oldDelegate.iconSize != iconSize;
  }
}
