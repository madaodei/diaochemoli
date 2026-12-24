import '../models/crane.dart';

/// 载荷表条目简写：
/// _e(臂长, 幅度, 额定起重量) 默认全伸支腿(full)、全周作业(all)
LoadChartEntry _e(
  double boomLength,
  double radius,
  double capacity, {
  OutriggerState outrigger = OutriggerState.full,
  LiftSector sector = LiftSector.all,
}) =>
    LoadChartEntry(
      boomLength: boomLength,
      radius: radius,
      capacity: capacity,
      outrigger: outrigger,
      sector: sector,
    );

final List<CraneModel> kCraneDatabase = [
  // ===== 130t：徐工 QY130K（载荷表待补全）=====
  CraneModel(
    tonnage: 130,
    brand: '徐工',
    model: 'QY130K（载荷表待补全）',
    boomLengths: [13.5, 18.5, 23.5, 28.5, 33.5, 38.5, 43.5, 48.5, 53.5, 58.5, 60.0],
    outriggerLength: 7.6,
    outriggerWidth: 8.0,
    boomPivotHeight: 3.0,
    loadChart: [
      _e(13.5, 3.0, 130.0), _e(13.5, 4.0, 110.0), _e(13.5, 5.0, 90.0),
    ],
  ),

  // ===== 160t：徐工 QY160K（载荷表待补全）=====
  CraneModel(
    tonnage: 160,
    brand: '徐工',
    model: 'QY160K（载荷表待补全）',
    boomLengths: [13.5, 18.5, 23.5, 28.5, 33.5, 38.5, 43.5, 48.5, 53.5, 58.5, 62.0],
    outriggerLength: 8.0,
    outriggerWidth: 8.4,
    boomPivotHeight: 3.2,
    loadChart: [
      _e(13.5, 3.0, 160.0), _e(13.5, 4.0, 140.0), _e(13.5, 5.0, 120.0),
    ],
  ),

  // ===== 200t：徐工 QY200K（载荷表待补全）=====
  CraneModel(
    tonnage: 200,
    brand: '徐工',
    model: 'QY200K（载荷表待补全）',
    boomLengths: [14.0, 19.5, 25.0, 30.5, 36.0, 41.5, 47.0, 52.5, 58.0, 63.5, 70.0],
    outriggerLength: 8.4,
    outriggerWidth: 8.8,
    boomPivotHeight: 3.5,
    loadChart: [
      _e(14.0, 3.0, 200.0), _e(14.0, 4.0, 170.0), _e(14.0, 5.0, 145.0),
    ],
  ),

  // ===== 260t：徐工 QY260K（载荷表待补全）=====
  CraneModel(
    tonnage: 260,
    brand: '徐工',
    model: 'QY260K（载荷表待补全）',
    boomLengths: [14.5, 20.0, 26.0, 32.0, 38.0, 44.0, 50.0, 56.0, 62.0, 68.0, 73.0],
    outriggerLength: 8.8,
    outriggerWidth: 9.2,
    boomPivotHeight: 3.6,
    loadChart: [
      _e(14.5, 3.0, 260.0), _e(14.5, 4.0, 230.0), _e(14.5, 5.0, 200.0),
    ],
  ),

  // ===== 300t：徐工 QY300K（载荷表待补全）=====
  CraneModel(
    tonnage: 300,
    brand: '徐工',
    model: 'QY300K（载荷表待补全）',
    boomLengths: [15.0, 21.0, 27.0, 33.0, 39.0, 45.0, 51.0, 57.0, 63.0, 69.0, 75.0],
    outriggerLength: 9.0,
    outriggerWidth: 9.5,
    boomPivotHeight: 3.8,
    loadChart: [
      _e(15.0, 3.0, 300.0), _e(15.0, 4.0, 265.0), _e(15.0, 5.0, 230.0),
    ],
  ),
];
