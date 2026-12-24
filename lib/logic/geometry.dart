import 'dart:math' as math;

double pointToRectDistance(double px, double py, double cx, double cy, double w, double d) {
  final dx = (px - cx).abs() - w / 2;
  final dy = (py - cy).abs() - d / 2;
  final ox = math.max(dx, 0.0);
  final oy = math.max(dy, 0.0);
  final outside = math.sqrt(ox * ox + oy * oy);
  final inside = math.min(math.max(dx, dy), 0.0);
  return outside + inside;
}

double slewEnvelopeToRect({
  required double radius,
  required double armHalfWidth,
  required double startDeg,
  required double endDeg,
  required double cx,
  required double cy,
  required double w,
  required double d,
  int samples = 36,
}) {
  double minDist = double.infinity;
  final start = math.min(startDeg, endDeg);
  final end = math.max(startDeg, endDeg);
  for (int i = 0; i <= samples; i++) {
    final deg = start + (end - start) * i / samples;
    final rad = deg * math.pi / 180;
    for (final r in [radius * 0.5, radius]) {
      final px = r * math.cos(rad);
      final py = r * math.sin(rad);
      final dist = pointToRectDistance(px, py, cx, cy, w, d) - armHalfWidth;
      if (dist < minDist) minDist = dist;
    }
  }
  return minDist;
}
