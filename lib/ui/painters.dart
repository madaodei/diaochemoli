import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/scenario.dart';

class TopViewPainter extends CustomPainter {
  final LiftScenario s;
  final double scale;
  TopViewPainter(this.s, {this.scale = 12});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final grid = Paint()..color = Colors.grey.shade300..strokeWidth = 1;
    for (double x = -20; x <= 20; x += 2) {
      canvas.drawLine(center + Offset(x * scale, -200),
          center + Offset(x * scale, 200), grid);
      canvas.drawLine(center + Offset(-200, x * scale),
          center + Offset(200, x * scale), grid);
    }
    canvas.drawCircle(center, 4, Paint()..color = Colors.blue);

    final sweep = (s.slewEndDeg - s.slewStartDeg) * math.pi / 180;
    final start = s.slewStartDeg * math.pi / 180;
    final rect = Rect.fromCircle(center: center, radius: s.radius * scale);
    final arc = Paint()
      ..color = Colors.orange.withOpacity(0.25)
      ..style = PaintingStyle.fill;
    canvas.drawArc(rect, start, sweep, true, arc);
    canvas.drawArc(rect, start, sweep, false,
        Paint()..color = Colors.orange..strokeWidth = 2);

    for (final o in s.obstacles) {
      final r = Rect.fromCenter(
        center: center + Offset(o.x * scale, o.y * scale),
        width: o.width * scale,
        height: o.depth * scale,
      );
      canvas.drawRect(r, Paint()..color = Colors.red.withOpacity(0.3));
      canvas.drawRect(r,
          Paint()..color = Colors.red..style = PaintingStyle.stroke..strokeWidth = 2);
      final tp = TextPainter(
        text: TextSpan(
            text: o.name, style: const TextStyle(color: Colors.red, fontSize: 12)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, r.topLeft + const Offset(2, 2));
    }
  }

  @override
  bool shouldRepaint(covariant TopViewPainter oldDelegate) => true;
}

class SideViewPainter extends CustomPainter {
  final LiftScenario s;
  final double scale;
  SideViewPainter(this.s, {this.scale = 10});

  @override
  void paint(Canvas canvas, Size size) {
    final groundY = size.height - 40;
    final pivot = Offset(size.width / 2, groundY - 20);
    canvas.drawLine(
        Offset(0, groundY), Offset(size.width, groundY), Paint()..color = Colors.black);

    final tip = pivot +
        Offset(
          s.boomLength * math.cos(s.boomAngleDeg * math.pi / 180) * scale,
          -s.boomLength * math.sin(s.boomAngleDeg * math.pi / 180) * scale,
        );
    canvas.drawLine(pivot, tip, Paint()..color = Colors.blue..strokeWidth = 4);

    final hook = tip + Offset(0, s.hookHeight * scale);
    canvas.drawLine(tip, hook, Paint()..color = Colors.black..strokeWidth = 1.5);
    canvas.drawCircle(hook, 4, Paint()..color = Colors.black);

    for (final o in s.obstacles) {
      final x = size.width / 2 + o.x * scale;
      final h = o.height * scale;
      final r = Rect.fromLTWH(
          x - o.width * scale / 2, groundY - h, o.width * scale, h);
      canvas.drawRect(r, Paint()..color = Colors.red.withOpacity(0.3));
      canvas.drawRect(r,
          Paint()..color = Colors.red..style = PaintingStyle.stroke..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(covariant SideViewPainter oldDelegate) => true;
}
