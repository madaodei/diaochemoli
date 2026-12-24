enum OutriggerState { full, half, retracted }
enum LiftSector { all, front, sideRear }

class LoadChartEntry {
  final double boomLength;
  final double radius;
  final double capacity;
  final OutriggerState outrigger;
  final LiftSector sector;
  const LoadChartEntry({
    required this.boomLength,
    required this.radius,
    required this.capacity,
    required this.outrigger,
    this.sector = LiftSector.all,
  });
}

class CraneModel {
  final int tonnage;
  final String brand;
  final String model;
  final List<double> boomLengths;
  final double outriggerLength;
  final double outriggerWidth;
  final double boomPivotHeight;
  final List<LoadChartEntry> loadChart;

  const CraneModel({
    required this.tonnage,
    required this.brand,
    required this.model,
    required this.boomLengths,
    required this.outriggerLength,
    required this.outriggerWidth,
    required this.boomPivotHeight,
    required this.loadChart,
  });

  String get displayName => '$brand $model（${tonnage}t）';

  double? ratedCapacity({
    required double boomLength,
    required double radius,
    required OutriggerState outrigger,
    LiftSector sector = LiftSector.all,
  }) {
    var candidates = loadChart.where((e) => e.outrigger == outrigger).toList();
    if (candidates.isEmpty) return null;

    final exact = candidates.where((e) => e.sector == sector).toList();
    if (exact.isNotEmpty) {
      candidates = exact;
    } else {
      candidates = candidates.where((e) => e.sector == LiftSector.all).toList();
    }
    if (candidates.isEmpty) return null;

    candidates.sort((a, b) =>
        (a.boomLength - boomLength).abs().compareTo((b.boomLength - boomLength).abs()));
    final nearestBoom = candidates.first.boomLength;
    final byBoom = candidates.where((e) => e.boomLength == nearestBoom).toList();

    byBoom.sort((a, b) => a.radius.compareTo(b.radius));
    final ge = byBoom.where((e) => e.radius >= radius).toList();
    if (ge.isNotEmpty) return ge.first.capacity;
    return null;
  }
}
