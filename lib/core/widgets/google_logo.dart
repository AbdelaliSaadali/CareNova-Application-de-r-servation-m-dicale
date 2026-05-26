import 'package:flutter/material.dart';

class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({
    super.key,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoogleLogoPainter(),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final center = Offset(radius, radius);
    final rect = Rect.fromCircle(center: center, radius: radius * 0.8);
    final double strokeWidth = radius * 0.38;

    // Draw Google arcs
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // 1. Red Top Arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(
      rect,
      -2.4, // Start angle (radians)
      1.25, // Sweep angle (radians)
      false,
      paint,
    );

    // 2. Yellow Left Arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(
      rect,
      -3.7,
      1.3,
      false,
      paint,
    );

    // 3. Green Bottom Arc
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(
      rect,
      0.15,
      2.45,
      false,
      paint,
    );

    // 4. Blue Right Arc and Horizontal Bar
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(
      rect,
      -1.15,
      1.3,
      false,
      paint,
    );

    // Draw horizontal bar inside G
    final Paint barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    
    // Draw the bar path
    final path = Path()
      ..moveTo(center.dx, center.dy - strokeWidth / 2)
      ..lineTo(center.dx + radius * 0.8, center.dy - strokeWidth / 2)
      ..lineTo(center.dx + radius * 0.8, center.dy + strokeWidth / 2)
      ..lineTo(center.dx, center.dy + strokeWidth / 2)
      ..close();
    canvas.drawPath(path, barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
