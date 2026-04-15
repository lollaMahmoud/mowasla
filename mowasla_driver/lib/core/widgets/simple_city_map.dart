import 'package:flutter/material.dart';

class SimpleMapPoint {
  const SimpleMapPoint({
    required this.x,
    required this.y,
    required this.color,
    required this.icon,
  });

  final double x;
  final double y;
  final Color color;
  final IconData icon;
}

class SimpleCityMap extends StatelessWidget {
  const SimpleCityMap({
    super.key,
    required this.points,
    this.height = 220,
  });

  final List<SimpleMapPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF101820),
            Color(0xFF13232F),
            Color(0xFF0D1218),
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CustomPaint(
          painter: _MapPainter(points),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter(this.points);

  final List<SimpleMapPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFF263846)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final minorRoadPaint = Paint()
      ..color = const Color(0xFF1C2D39)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final grid = [
      [Offset(size.width * 0.08, size.height * 0.2), Offset(size.width * 0.92, size.height * 0.2)],
      [Offset(size.width * 0.15, size.height * 0.48), Offset(size.width * 0.88, size.height * 0.48)],
      [Offset(size.width * 0.08, size.height * 0.78), Offset(size.width * 0.92, size.height * 0.78)],
      [Offset(size.width * 0.24, size.height * 0.08), Offset(size.width * 0.24, size.height * 0.92)],
      [Offset(size.width * 0.58, size.height * 0.06), Offset(size.width * 0.58, size.height * 0.94)],
      [Offset(size.width * 0.82, size.height * 0.1), Offset(size.width * 0.82, size.height * 0.9)],
    ];

    for (final segment in grid) {
      canvas.drawLine(segment[0], segment[1], roadPaint);
    }

    canvas.drawLine(
      Offset(size.width * 0.05, size.height * 0.6),
      Offset(size.width * 0.42, size.height * 0.9),
      minorRoadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.38, size.height * 0.08),
      Offset(size.width * 0.9, size.height * 0.58),
      minorRoadPaint,
    );

    final areaPaint = Paint()..color = const Color(0x1426D0CE);
    canvas.drawCircle(Offset(size.width * 0.24, size.height * 0.24), 34, areaPaint);
    canvas.drawCircle(Offset(size.width * 0.74, size.height * 0.68), 48, areaPaint);

    for (final point in points) {
      final center = Offset(point.x * size.width, point.y * size.height);
      final haloPaint = Paint()..color = point.color.withValues(alpha: 0.18);
      final markerPaint = Paint()..color = point.color;
      canvas.drawCircle(center, 16, haloPaint);
      canvas.drawCircle(center, 8, markerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}
