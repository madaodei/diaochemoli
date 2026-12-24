import 'dart:math' as math;
import '../models/crane.dart';
import '../models/scenario.dart';
import 'geometry.dart';

class EvalResult {
  final double? rated;
  final double? loadRate;
  final bool capacityOk;
  final double? minPlanClearance;
  final double? minHeightClearance;
  final List<String> warnings;
  const EvalResult({
    this.rated,
    this.loadRate,
    this.capacityOk = false,
    this.minPlanClearance,
    this.minHeightClearance,
    this.warnings = const [],
  });
}

EvalResult evaluate(CraneModel crane, LiftScenario s) {
  final warnings = <String>[];

  final rated = crane.ratedCapacity(
    boomLength: s.boomLength,
    radius: s.radius,
    outrigger: s.outrigger,
    sector: s.sector,
  );
  double? loadRate;
  bool capacityOk = false;
  if (rated == null) {
    warnings.add('当前臂长/幅度/方位组合超出工况表范围，禁止作业');
  } else {
    loadRate = s.loadWeight / rated;
    capacityOk = loadRate <= 1.0;
    if (loadRate > 1.0) {
      warnings.add('负载率 ${(loadRate * 100).toStringAsFixed(0)}% > 100%，超载');
    } else if (loadRate > 0.9) {
      warnings.add('负载率 ${(loadRate * 100).toStringAsFixed(0)}%，接近额定');
    }
  }

  double minPlan = double.infinity;
  for (final o in s.obstacles) {
    final d = slewEnvelopeToRect(
      radius: s.radius,
      armHalfWidth: 0.5,
      startDeg: s.slewStartDeg,
      endDeg: s.slewEndDeg,
      cx: o.x,
      cy: o.y,
      w: o.width,
      d: o.depth,
    );
    if (d < minPlan) minPlan = d;

    final threshold = o.effectiveClearance(s.safetyDistance);
    if (d < threshold) {
      warnings.add(
        '${o.name} 平面净空 ${d.toStringAsFixed(2)}m < 阈值 ${threshold.toStringAsFixed(1)}m',
      );
    }
  }

  final tipHeight = crane.boomPivotHeight +
      s.boomLength * math.sin(s.boomAngleDeg * math.pi / 180);
  final loadBottom = tipHeight - s.hookHeight;
  double minHeight = double.infinity;
  for (final o in s.obstacles) {
    final h = loadBottom - o.height;
    if (h < minHeight) minHeight = h;
  }
  if (minHeight.isFinite && minHeight < 0) {
    warnings.add('吊物低于障碍物顶面，存在高度碰撞风险');
  }

  return EvalResult(
    rated: rated,
    loadRate: loadRate,
    capacityOk: capacityOk,
    minPlanClearance: minPlan.isFinite ? minPlan : null,
    minHeightClearance: minHeight.isFinite ? minHeight : null,
    warnings: warnings,
  );
}
