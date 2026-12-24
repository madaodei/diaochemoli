import 'crane.dart';

class Obstacle {
  final String name;
  final double x, y;
  final double width, depth;
  final double height;
  final double? clearanceOverride;

  const Obstacle({
    required this.name,
    required this.x,
    required this.y,
    required this.width,
    required this.depth,
    required this.height,
    this.clearanceOverride,
  });

  double effectiveClearance(double globalSafety) =>
      clearanceOverride ?? globalSafety;
}

class LiftScenario {
  double loadWeight;
  double radius;
  double boomLength;
  double boomAngleDeg;
  double hookHeight;
  double slewStartDeg;
  double slewEndDeg;
  double safetyDistance;
  OutriggerState outrigger;
  LiftSector sector;
  List<Obstacle> obstacles;

  LiftScenario({
    this.loadWeight = 5,
    this.radius = 8,
    this.boomLength = 16,
    this.boomAngleDeg = 45,
    this.hookHeight = 2,
    this.slewStartDeg = 0,
    this.slewEndDeg = 90,
    this.safetyDistance = 1.0,
    this.outrigger = OutriggerState.full,
    this.sector = LiftSector.sideRear,
    List<Obstacle>? obstacles,
  }) : obstacles = obstacles ?? [];
}
