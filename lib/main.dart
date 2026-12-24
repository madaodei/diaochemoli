// 吊车模拟（单文件版）
// 界面与数据来自网页版「吊车模拟」定稿版：坐标网格推演 + 八档性能表
// （12 吨 JPC120G 照片表；25–300 吨三一官网各车型主臂表）。
// 只依赖 flutter/material 与 dart:math，无第三方包。
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const CraneApp());

class CraneApp extends StatelessWidget {
  const CraneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '吊车模拟',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF57C00)),
        useMaterial3: true,
      ),
      home: const CraneHomePage(),
    );
  }
}

// ---------- 性能表数据（与网页版定稿同步，2026-12-24） ----------
// 12 吨：JPC120G 半伸支腿 4.4 米、正侧方/正后方作业起重性能表，
//   按用户提供的性能表照片逐格转录（原表 kg 换算为 t，空格=null，倍率行保留）。
//   此表无正前方数值，支腿全伸时不能套用。
// 25–300 吨：三一官网汽车起重机产品列表各车型单行本主臂表
//   （支腿全伸 100%、360°、最大配重，全部臂长列与半径行），
//   与网页版同一批数据，由脚本从网页版数据生成，未手抄。
// 数值含吊钩吊具重量，半径为吊载后实际半径。
class LoadChart {
  const LoadChart({
    required this.tonnage,
    required this.model,
    required this.condition,
    required this.source,
    required this.booms,
    required this.radii,
    required this.rows,
    this.reeving,
  });
  final int tonnage;
  final String model; // 车型
  final String condition; // 工况条件
  final String source; // 来源（样本链接或照片说明）
  final List<double> booms; // 主臂长度列（m）
  final List<double> radii; // 工作半径行（m）
  final List<List<double?>> rows; // 行=半径，列=臂长，格=额定起重量（t），null=原表无此工况
  final List<int>? reeving; // 倍率行（仅 12 吨原表有）
}

const List<LoadChart> kCharts = [
  LoadChart(
    tonnage: 12, model: 'JPC120G', condition: '半伸支腿 4.4m · 正侧方/正后方',
    source: '来源：你提供的 JPC120G 性能表照片（原表单位 kg，已换算为 t；空格为原表无此工况）。',
    booms: [9.55, 13.9, 18.25, 22.6, 26.95, 31.3],
    radii: [3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 6.5, 7.0, 7.5, 8.0, 9.0, 10.0, 11.0, 12.0, 14.0, 16.0, 18.0, 20.0],
    rows: [
      [12.0, null, null, null, null, null], // 半径 3.0 m
      [12.0, 10.5, 9.2, 7.7, null, null], // 半径 3.5 m
      [11.2, 10.5, 9.1, 7.4, null, null], // 半径 4.0 m
      [10.5, 10.0, 8.8, 7.0, 5.7, null], // 半径 4.5 m
      [8.4, 8.6, 8.6, 6.6, 5.4, null], // 半径 5.0 m
      [6.9, 7.2, 7.2, 6.2, 5.1, null], // 半径 5.5 m
      [5.8, 6.1, 6.2, 6.1, 4.9, 4.5], // 半径 6.0 m
      [4.9, 5.2, 5.3, 5.3, 4.6, 4.2], // 半径 6.5 m
      [4.2, 4.5, 4.6, 4.7, 4.4, 4.0], // 半径 7.0 m
      [null, 4.0, 4.1, 4.1, 4.2, 3.7], // 半径 7.5 m
      [null, 3.5, 3.6, 3.7, 3.7, 3.4], // 半径 8.0 m
      [null, 2.8, 2.9, 3.0, 3.0, 3.0], // 半径 9.0 m
      [null, 2.2, 2.3, 2.4, 2.5, 2.5], // 半径 10.0 m
      [null, 1.8, 1.95, 2.0, 2.0, 2.1], // 半径 11.0 m
      [null, null, 1.65, 1.7, 1.7, 1.8], // 半径 12.0 m
      [null, null, 1.15, 1.2, 1.2, 1.3], // 半径 14.0 m
      [null, null, null, 0.85, 0.9, 0.9], // 半径 16.0 m
      [null, null, null, 0.6, 0.65, 0.65], // 半径 18.0 m
      [null, null, null, null, 0.45, 0.45], // 半径 20.0 m
    ],
    reeving: [6, 6, 5, 4, 3, 3],
  ),
  LoadChart(
    tonnage: 25, model: '三一 STC250C5-8（25款）', condition: '支腿全伸100% · 360° · 配重 6.8t',
    source: 'https://cos-www.sanygroup.com/2025/04/22/STC250C5-8(25款)中文版20250114(1).pdf',
    booms: [10.7, 14.5, 16.4, 18.3, 22.0, 24.0, 27.7, 29.6, 33.4, 35.3, 41.0],
    radii: [3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 6.5, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0, 15.0, 16.0, 18.0, 20.0, 22.0, 24.0, 26.0, 28.0, 30.0, 32.0],
    rows: [
      [25.0, 25.0, 19.6, null, null, null, null, null, null, null, null], // 半径 3.0 m
      [25.0, 25.0, 19.6, null, null, null, null, null, null, null, null], // 半径 3.5 m
      [24.8, 24.0, 19.6, 20.5, 18.0, null, null, null, null, null, null], // 半径 4.0 m
      [24.0, 23.0, 19.6, 20.0, 18.0, 17.6, null, null, null, null, null], // 半径 4.5 m
      [22.5, 22.0, 19.6, 19.5, 18.0, 17.6, null, null, null, null, null], // 半径 5.0 m
      [21.2, 20.0, 19.0, 19.0, 17.8, 17.6, 12.0, null, null, null, null], // 半径 5.5 m
      [19.2, 18.6, 18.0, 17.8, 17.5, 16.7, 12.0, 13.5, null, null, null], // 半径 6.0 m
      [17.5, 17.5, 17.2, 16.5, 16.8, 15.6, 12.0, 13.5, 8.5, null, null], // 半径 6.5 m
      [15.8, 16.0, 16.4, 15.5, 15.2, 14.6, 11.5, 13.0, 8.5, 10.0, null], // 半径 7.0 m
      [13.5, 13.4, 14.2, 13.0, 14.0, 13.0, 10.5, 12.0, 8.1, 10.0, null], // 半径 8.0 m
      [null, 11.2, 12.5, 11.2, 12.5, 11.4, 9.4, 11.0, 8.0, 9.5, 7.0], // 半径 9.0 m
      [null, 9.0, 10.5, 9.0, 10.7, 9.8, 8.5, 10.0, 7.4, 8.5, 7.0], // 半径 10.0 m
      [null, 7.8, 9.0, 7.5, 9.2, 8.2, 7.8, 8.7, 6.7, 7.8, 6.6], // 半径 11.0 m
      [null, null, 7.8, 6.3, 8.0, 7.0, 7.1, 7.5, 6.2, 7.2, 6.1], // 半径 12.0 m
      [null, null, null, 5.3, 6.9, 6.0, 6.5, 6.4, 5.7, 6.6, 5.7], // 半径 13.0 m
      [null, null, null, 4.5, 6.3, 5.2, 6.0, 5.6, 5.2, 5.8, 5.3], // 半径 14.0 m
      [null, null, null, null, 5.4, 4.5, 5.5, 4.9, 4.8, 5.1, 4.9], // 半径 15.0 m
      [null, null, null, null, 4.8, 3.8, 5.0, 4.2, 4.4, 4.5, 4.5], // 半径 16.0 m
      [null, null, null, null, null, 2.8, 4.0, 3.3, 3.9, 3.5, 3.7], // 半径 18.0 m
      [null, null, null, null, null, null, 3.2, 2.5, 3.5, 2.8, 2.9], // 半径 20.0 m
      [null, null, null, null, null, null, 2.7, 2.0, 2.8, 2.2, 2.3], // 半径 22.0 m
      [null, null, null, null, null, null, null, 1.4, 2.3, 1.7, 1.8], // 半径 24.0 m
      [null, null, null, null, null, null, null, null, 1.9, 1.3, 1.4], // 半径 26.0 m
      [null, null, null, null, null, null, null, null, null, 1.0, 1.1], // 半径 28.0 m
      [null, null, null, null, null, null, null, null, null, null, 0.8], // 半径 30.0 m
      [null, null, null, null, null, null, null, null, null, null, 0.6], // 半径 32.0 m
    ],
  ),
  LoadChart(
    tonnage: 50, model: '三一 STC500C5-8 Pro（26款）', condition: '支腿全伸100% · 360° · 配重 11t',
    source: 'https://cos-www.sanygroup.com/2026/09/11/STC500C5-8Pro(26款)单行本中文版20251230(1)(1).pdf',
    booms: [11.9, 16.2, 18.3, 20.4, 22.6, 24.7, 26.8, 29.0, 31.1, 33.2, 35.4, 37.5, 39.6, 41.8, 46.0],
    radii: [3.0, 3.5, 4.0, 4.5, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 24.0, 26.0, 28.0, 30.0, 32.0, 34.0, 36.0, 38.0, 40.0],
    rows: [
      [50.0, 46.2, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.0 m
      [50.0, 46.2, 27.0, 36.0, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.5 m
      [48.0, 46.0, 27.0, 36.0, 27.0, null, null, null, null, null, null, null, null, null, null], // 半径 4.0 m
      [45.0, 44.0, 27.0, 36.0, 27.0, 26.0, null, null, null, null, null, null, null, null, null], // 半径 4.5 m
      [43.0, 40.5, 27.0, 34.0, 27.0, 26.0, 27.0, null, null, null, null, null, null, null, null], // 半径 5.0 m
      [35.5, 33.8, 27.0, 32.6, 27.0, 25.2, 26.0, 25.0, 18.5, 21.2, null, null, null, null, null], // 半径 6.0 m
      [30.0, 28.5, 27.0, 28.5, 27.0, 23.6, 25.8, 25.0, 17.3, 21.2, 16.8, 13.0, null, null, null], // 半径 7.0 m
      [26.0, 24.2, 25.5, 25.0, 24.6, 21.8, 23.5, 23.0, 15.7, 20.2, 15.6, 12.4, 15.6, 11.6, null], // 半径 8.0 m
      [22.5, 21.0, 22.5, 21.5, 22.0, 20.2, 21.0, 21.0, 15.2, 18.6, 14.7, 11.6, 15.2, 11.6, 11.0], // 半径 9.0 m
      [null, 18.7, 20.0, 18.5, 19.3, 18.8, 18.6, 19.3, 14.2, 17.2, 14.2, 11.0, 14.5, 11.2, 11.0], // 半径 10.0 m
      [null, 15.0, 16.2, 14.7, 15.7, 16.6, 15.2, 15.8, 12.3, 15.0, 13.2, 10.0, 13.8, 10.1, 11.0], // 半径 12.0 m
      [null, null, 12.8, 11.0, 12.3, 13.3, 11.9, 12.9, 10.7, 12.3, 11.9, 9.0, 12.0, 9.0, 10.1], // 半径 14.0 m
      [null, null, null, 8.4, 9.7, 10.7, 9.3, 10.2, 9.2, 9.9, 10.2, 8.0, 9.8, 8.4, 9.0], // 半径 16.0 m
      [null, null, null, null, 7.7, 8.7, 7.4, 8.3, 8.1, 7.9, 8.6, 7.1, 8.3, 7.9, 8.2], // 半径 18.0 m
      [null, null, null, null, null, 7.3, 5.9, 6.8, 7.2, 6.5, 7.1, 6.5, 6.8, 7.0, 6.9], // 半径 20.0 m
      [null, null, null, null, null, null, 4.8, 5.6, 6.4, 5.3, 6.0, 5.6, 5.6, 6.1, 5.9], // 半径 22.0 m
      [null, null, null, null, null, null, null, 4.7, 5.4, 4.4, 5.0, 5.0, 4.7, 5.2, 4.9], // 半径 24.0 m
      [null, null, null, null, null, null, null, null, 4.6, 3.6, 4.3, 4.5, 3.9, 4.5, 4.2], // 半径 26.0 m
      [null, null, null, null, null, null, null, null, null, 3.0, 3.6, 4.1, 3.3, 3.8, 3.5], // 半径 28.0 m
      [null, null, null, null, null, null, null, null, null, null, 3.0, 3.7, 2.7, 3.3, 3.0], // 半径 30.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 3.1, 2.3, 2.8, 2.5], // 半径 32.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 1.8, 2.4, 2.1], // 半径 34.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 2.0, 1.7], // 半径 36.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, null, 1.4], // 半径 38.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, null, 1.1], // 半径 40.0 m
    ],
  ),
  LoadChart(
    tonnage: 80, model: '三一 STC800C5-8 Pro（26款）', condition: '支腿全伸100% · 360° · 配重 18t',
    source: 'https://cos-www.sanygroup.com/2026/08/17/STC800C5-8Pro单行本中文版20260312(1).pdf',
    booms: [12.5, 17.0, 19.3, 21.5, 23.8, 26.0, 28.3, 30.6, 32.8, 35.1, 37.3, 39.6, 41.8, 44.1, 48.6],
    radii: [3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 24.0, 26.0, 28.0, 30.0, 32.0, 34.0, 36.0, 38.0, 40.0, 42.0],
    rows: [
      [80.0, 64.0, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.0 m
      [69.0, 64.0, 32.5, 46.0, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.5 m
      [64.0, 64.0, 32.5, 46.0, 32.5, null, null, null, null, null, null, null, null, null, null], // 半径 4.0 m
      [60.5, 57.0, 32.5, 46.0, 32.5, 32.5, null, null, null, null, null, null, null, null, null], // 半径 4.5 m
      [56.9, 54.0, 32.5, 46.0, 32.5, 32.5, 32.5, null, null, null, null, null, null, null, null], // 半径 5.0 m
      [52.6, 49.9, 32.5, 45.0, 32.5, 32.5, 32.5, null, null, null, null, null, null, null, null], // 半径 5.5 m
      [49.0, 46.5, 32.5, 42.0, 32.5, 32.5, 32.5, 32.0, 23.8, null, null, null, null, null, null], // 半径 6.0 m
      [40.0, 38.0, 32.5, 36.5, 32.5, 30.5, 32.5, 32.0, 23.0, 28.0, 21.5, null, null, null, null], // 半径 7.0 m
      [34.8, 33.0, 32.5, 32.5, 32.5, 28.8, 29.8, 31.0, 21.7, 26.5, 21.0, 17.0, 19.8, null, null], // 半径 8.0 m
      [30.0, 28.5, 31.7, 30.4, 30.0, 25.5, 26.5, 28.0, 19.3, 25.0, 20.5, 16.1, 19.0, 15.5, null], // 半径 9.0 m
      [null, 25.4, 28.5, 26.8, 27.5, 23.5, 24.0, 25.5, 17.5, 22.6, 19.5, 15.2, 18.5, 15.2, null], // 半径 10.0 m
      [null, 22.4, 25.2, 22.6, 24.4, 21.0, 21.8, 23.3, 16.5, 20.7, 18.5, 14.3, 17.7, 14.8, 13.5], // 半径 11.0 m
      [null, 19.6, 21.7, 19.3, 21.0, 19.0, 19.9, 21.5, 15.5, 18.8, 17.9, 13.6, 17.0, 14.0, 12.9], // 半径 12.0 m
      [null, 14.8, 16.8, 14.5, 16.1, 16.0, 15.6, 16.8, 14.5, 16.0, 15.8, 12.0, 15.5, 13.0, 12.0], // 半径 14.0 m
      [null, null, 13.4, 11.2, 12.8, 13.5, 12.3, 13.4, 12.5, 13.0, 13.8, 10.8, 13.3, 12.0, 11.0], // 半径 16.0 m
      [null, null, null, 8.8, 10.3, 11.6, 9.9, 11.0, 10.9, 10.5, 11.4, 9.6, 10.9, 11.0, 10.0], // 半径 18.0 m
      [null, null, null, null, 8.5, 9.7, 8.0, 9.1, 9.8, 8.7, 9.5, 8.9, 9.1, 9.7, 9.1], // 半径 20.0 m
      [null, null, null, null, null, 8.2, 6.6, 7.6, 8.5, 7.2, 8.0, 8.1, 7.6, 8.3, 7.9], // 半径 22.0 m
      [null, null, null, null, null, null, 5.4, 6.5, 7.3, 6.0, 6.8, 7.4, 6.4, 7.1, 6.7], // 半径 24.0 m
      [null, null, null, null, null, null, null, 5.5, 6.3, 5.1, 5.9, 6.5, 5.5, 6.1, 5.7], // 半径 26.0 m
      [null, null, null, null, null, null, null, null, 5.5, 4.3, 5.0, 5.7, 4.7, 5.3, 4.9], // 半径 28.0 m
      [null, null, null, null, null, null, null, null, null, 3.6, 4.3, 5.0, 4.0, 4.6, 4.2], // 半径 30.0 m
      [null, null, null, null, null, null, null, null, null, null, 3.7, 4.4, 3.4, 4.0, 3.6], // 半径 32.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 3.9, 2.9, 3.5, 3.1], // 半径 34.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 3.4, 2.4, 3.0, 2.7], // 半径 36.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 2.6, 2.3], // 半径 38.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, null, 1.9], // 半径 40.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, null, 1.6], // 半径 42.0 m
    ],
  ),
  LoadChart(
    tonnage: 100, model: '三一 STC1000C7-8（25款）', condition: '支腿全伸100% · 360° · 配重 36t',
    source: 'https://cos-www.sanygroup.com/2025/04/22/STC1000C7-8(25款)单行本中文版20250205.pdf',
    booms: [13.0, 17.4, 21.8, 26.2, 30.5, 34.9, 39.2, 43.6, 48.0, 52.4, 56.7, 61.1, 65.4, 70.0],
    radii: [3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 6.5, 7.0, 7.5, 8.0, 9.0, 10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 24.0, 26.0, 28.0, 30.0, 32.0, 34.0, 36.0, 38.0, 40.0, 42.0, 44.0, 46.0, 48.0, 50.0, 52.0, 54.0, 56.0, 58.0, 60.0],
    rows: [
      [100.0, 76.0, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.0 m
      [80.0, 75.0, 68.0, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.5 m
      [76.0, 73.0, 67.0, null, null, null, null, null, null, null, null, null, null, null], // 半径 4.0 m
      [72.0, 70.8, 67.0, 58.0, null, null, null, null, null, null, null, null, null, null], // 半径 4.5 m
      [68.0, 66.1, 64.9, 56.0, null, null, null, null, null, null, null, null, null, null], // 半径 5.0 m
      [63.5, 62.0, 60.0, 54.0, 48.0, null, null, null, null, null, null, null, null, null], // 半径 5.5 m
      [60.5, 58.4, 56.0, 51.5, 45.0, null, null, null, null, null, null, null, null, null], // 半径 6.0 m
      [55.0, 54.0, 53.0, 49.0, 43.0, 44.0, null, null, null, null, null, null, null, null], // 半径 6.5 m
      [50.0, 49.5, 50.0, 47.0, 42.0, 42.5, null, null, null, null, null, null, null, null], // 半径 7.0 m
      [46.5, 46.0, 46.3, 45.0, 41.0, 41.0, 38.0, null, null, null, null, null, null, null], // 半径 7.5 m
      [43.0, 43.5, 44.0, 43.0, 40.0, 40.0, 36.5, null, null, null, null, null, null, null], // 半径 8.0 m
      [37.0, 39.0, 39.5, 39.0, 37.0, 37.0, 34.5, 28.5, null, null, null, null, null, null], // 半径 9.0 m
      [null, 34.7, 35.0, 34.5, 34.0, 34.0, 33.0, 26.5, 26.0, null, null, null, null, null], // 半径 10.0 m
      [null, 28.5, 28.7, 28.3, 29.0, 29.0, 29.5, 22.7, 22.5, 20.7, 16.8, null, null, null], // 半径 12.0 m
      [null, null, 24.2, 24.3, 24.7, 24.7, 24.9, 20.6, 21.0, 18.2, 16.8, 13.4, 10.8, null], // 半径 14.0 m
      [null, null, 20.8, 21.3, 21.2, 21.4, 21.4, 17.9, 17.7, 16.2, 14.7, 13.4, 10.5, 8.2], // 半径 16.0 m
      [null, null, null, 19.0, 18.1, 18.7, 18.7, 15.2, 16.1, 14.7, 13.5, 12.0, 10.2, 8.2], // 半径 18.0 m
      [null, null, null, 17.1, 16.1, 16.2, 16.6, 13.9, 14.1, 13.8, 12.5, 11.2, 9.6, 8.2], // 半径 20.0 m
      [null, null, null, null, 14.3, 14.3, 14.8, 12.5, 12.2, 12.2, 12.1, 10.4, 9.1, 8.2], // 半径 22.0 m
      [null, null, null, null, 13.0, 12.9, 12.8, 12.0, 10.7, 11.0, 11.1, 9.7, 8.5, 8.2], // 半径 24.0 m
      [null, null, null, null, null, 11.7, 11.1, 10.5, 9.8, 9.6, 10.2, 9.3, 7.9, 8.2], // 半径 26.0 m
      [null, null, null, null, null, 10.5, 9.7, 9.1, 9.0, 8.9, 8.7, 8.5, 7.2, 8.0], // 半径 28.0 m
      [null, null, null, null, null, null, 8.5, 8.0, 7.8, 8.1, 7.6, 7.8, 6.6, 7.4], // 半径 30.0 m
      [null, null, null, null, null, null, 8.0, 7.3, 7.3, 7.4, 7.1, 7.0, 6.1, 6.5], // 半径 32.0 m
      [null, null, null, null, null, null, null, 6.4, 6.4, 7.0, 6.2, 6.3, 5.7, 5.9], // 半径 34.0 m
      [null, null, null, null, null, null, null, 5.6, 5.9, 6.5, 5.8, 5.7, 5.5, 5.5], // 半径 36.0 m
      [null, null, null, null, null, null, null, null, 5.2, 6.0, 5.4, 5.4, 5.1, 4.8], // 半径 38.0 m
      [null, null, null, null, null, null, null, null, 5.0, 5.4, 4.8, 5.1, 4.7, 4.4], // 半径 40.0 m
      [null, null, null, null, null, null, null, null, null, 4.9, 4.3, 4.6, 4.2, 4.2], // 半径 42.0 m
      [null, null, null, null, null, null, null, null, null, 4.4, 3.8, 4.1, 3.7, 3.7], // 半径 44.0 m
      [null, null, null, null, null, null, null, null, null, null, 3.3, 3.7, 3.2, 3.2], // 半径 46.0 m
      [null, null, null, null, null, null, null, null, null, null, 2.9, 3.3, 2.8, 2.8], // 半径 48.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 2.9, 2.4, 2.5], // 半径 50.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 2.5, 2.1, 2.1], // 半径 52.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 1.8, 1.8], // 半径 54.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 1.5, 1.5], // 半径 56.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 1.2], // 半径 58.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 1.0], // 半径 60.0 m
    ],
  ),
  LoadChart(
    tonnage: 130, model: '三一 STC1300C8-8（4桥26款）', condition: '支腿全伸100% · 360° · 配重 42t',
    source: 'https://cos-www.sanygroup.com/2026/09/11/STC1300C8-8(26款)单行本中文版20260701(1).pdf',
    booms: [13.0, 17.4, 21.7, 26.1, 30.4, 34.8, 39.1, 43.3, 47.6, 51.9, 56.3, 60.6, 65.0, 69.1, 73.3, 74.7, 77.0, 78.5],
    radii: [3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 6.5, 7.0, 7.5, 8.0, 9.0, 10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 24.0, 26.0, 28.0, 30.0, 32.0, 34.0, 36.0, 38.0, 40.0, 42.0, 44.0, 46.0, 48.0, 50.0, 52.0, 54.0, 56.0, 58.0, 60.0, 62.0],
    rows: [
      [130.0, 90.0, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.0 m
      [90.0, 90.0, 82.5, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.5 m
      [86.5, 90.0, 82.5, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 4.0 m
      [83.8, 85.1, 82.5, 67.5, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 4.5 m
      [80.0, 78.6, 79.4, 67.5, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 5.0 m
      [75.0, 73.2, 74.5, 67.5, 60.0, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 5.5 m
      [74.0, 69.2, 70.1, 67.5, 60.0, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 6.0 m
      [67.0, 65.7, 66.1, 65.2, 60.0, 52.5, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 6.5 m
      [60.5, 62.6, 62.5, 61.7, 60.0, 52.5, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 7.0 m
      [55.0, 58.7, 58.2, 58.3, 58.0, 52.5, 44.6, null, null, null, null, null, null, null, null, null, null, null], // 半径 7.5 m
      [50.0, 54.6, 53.9, 54.2, 54.8, 52.0, 44.6, null, null, null, null, null, null, null, null, null, null, null], // 半径 8.0 m
      [43.5, 47.8, 48.2, 47.4, 48.0, 47.1, 44.6, 37.5, null, null, null, null, null, null, null, null, null, null], // 半径 9.0 m
      [null, 42.4, 42.7, 43.0, 42.5, 43.1, 41.4, 37.5, 27.5, null, null, null, null, null, null, null, null, null], // 半径 10.0 m
      [null, 34.9, 34.4, 34.9, 34.2, 34.8, 35.2, 33.6, 27.0, 22.1, 18.7, null, null, null, null, null, null, null], // 半径 12.0 m
      [null, null, 28.4, 29.0, 28.4, 28.9, 29.0, 27.6, 23.3, 22.1, 18.7, 15.7, 11.5, null, null, null, null, null], // 半径 14.0 m
      [null, null, 24.7, 24.5, 25.1, 24.4, 24.5, 23.1, 20.5, 21.0, 18.7, 15.7, 11.5, 9.7, 8.5, 7.1, 6.8, null], // 半径 16.0 m
      [null, null, null, 21.0, 21.6, 20.9, 21.2, 19.8, 18.5, 17.1, 17.5, 15.1, 11.5, 9.7, 8.5, 7.1, 6.8, 6.5], // 半径 18.0 m
      [null, null, null, 18.2, 18.8, 18.9, 18.5, 17.3, 17.3, 14.7, 16.2, 15.0, 11.5, 9.7, 8.5, 7.1, 6.8, 6.5], // 半径 20.0 m
      [null, null, null, null, 16.3, 17.0, 16.2, 15.3, 15.8, 13.3, 14.1, 13.2, 11.5, 9.7, 8.2, 7.1, 6.8, 6.5], // 半径 22.0 m
      [null, null, null, null, 14.0, 14.7, 14.1, 13.8, 14.4, 12.1, 12.7, 12.7, 11.5, 9.7, 7.9, 6.9, 6.6, 6.3], // 半径 24.0 m
      [null, null, null, null, null, 12.8, 13.1, 12.5, 13.2, 10.7, 11.2, 11.6, 11.2, 9.7, 7.5, 6.5, 6.4, 6.1], // 半径 26.0 m
      [null, null, null, null, null, 11.2, 11.9, 11.2, 11.6, 9.5, 10.1, 10.7, 10.5, 9.7, 7.1, 6.3, 6.2, 5.9], // 半径 28.0 m
      [null, null, null, null, null, null, 10.5, 10.3, 10.2, 8.6, 8.9, 9.1, 9.5, 9.7, 6.7, 6.1, 6.0, 5.6], // 半径 30.0 m
      [null, null, null, null, null, null, 9.3, 9.6, 9.1, 7.7, 7.9, 8.1, 8.8, 8.5, 6.3, 5.8, 5.8, 5.4], // 半径 32.0 m
      [null, null, null, null, null, null, null, 8.8, 8.0, 7.0, 7.2, 7.5, 7.8, 7.6, 6.0, 5.5, 5.6, 5.1], // 半径 34.0 m
      [null, null, null, null, null, null, null, 7.9, 7.1, 6.5, 6.6, 6.7, 6.9, 6.8, 5.7, 5.2, 5.4, 4.9], // 半径 36.0 m
      [null, null, null, null, null, null, null, null, 6.3, 6.1, 6.2, 6.0, 6.2, 6.0, 5.4, 5.0, 5.2, 4.6], // 半径 38.0 m
      [null, null, null, null, null, null, null, null, 5.6, 5.4, 5.7, 5.6, 5.7, 5.3, 5.2, 4.8, 4.8, 4.3], // 半径 40.0 m
      [null, null, null, null, null, null, null, null, null, 4.7, 5.1, 5.0, 5.2, 4.8, 4.8, 4.6, 4.3, 3.9], // 半径 42.0 m
      [null, null, null, null, null, null, null, null, null, 4.2, 4.5, 4.4, 4.7, 4.2, 4.2, 4.3, 4.0, 3.5], // 半径 44.0 m
      [null, null, null, null, null, null, null, null, null, null, 4.0, 3.9, 4.3, 4.0, 3.7, 3.8, 3.5, 3.2], // 半径 46.0 m
      [null, null, null, null, null, null, null, null, null, null, 3.5, 3.5, 3.9, 3.6, 3.2, 3.3, 3.2, 3.0], // 半径 48.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 3.2, 3.5, 3.2, 2.8, 2.9, 2.9, 2.8], // 半径 50.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 2.9, 3.1, 2.8, 2.4, 2.5, 2.5, 2.4], // 半径 52.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 2.7, 2.5, 2.0, 2.1, 2.2, 2.1], // 半径 54.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 2.4, 2.2, 1.7, 1.8, 1.8, 1.7], // 半径 56.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 1.8, 1.4, 1.5, 1.5, 1.4], // 半径 58.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 1.6, 1.1, 1.2, 1.2, 1.1], // 半径 60.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, null, 0.9, 0.9, 1.0, 0.9], // 半径 62.0 m
    ],
  ),
  LoadChart(
    tonnage: 200, model: '三一 STC2000C8-8', condition: '支腿全伸100% · 360° · 配重 61t',
    source: 'https://cos-www.sanygroup.com/2024/03/26/STC2000C8-8(24款)单行本中文版20240129.pdf',
    booms: [15.1, 20.1, 21.0, 29.9, 34.9, 39.8, 44.8, 49.6, 54.5, 59.4, 69.2, 74.1, 79.2, 84.0, 85.7, 88.3, 90.0],
    radii: [3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 7.0, 8.0, 9.0, 10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 24.0, 26.0, 28.0, 30.0, 32.0, 34.0, 36.0, 38.0, 40.0, 42.0, 44.0, 46.0, 48.0, 50.0, 52.0, 54.0, 56.0, 58.0, 60.0, 62.0, 64.0, 66.0, 68.0, 70.0, 72.0, 74.0, 76.0],
    rows: [
      [200.0, 115.0, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.0 m
      [150.0, 112.0, 99.7, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.5 m
      [130.0, 109.0, 94.0, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 4.0 m
      [114.5, 107.4, 92.7, 90.0, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 4.5 m
      [107.0, 98.6, 90.5, 87.5, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 5.0 m
      [100.4, 93.6, 85.7, 84.6, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 5.5 m
      [94.4, 87.3, 81.4, 81.6, 75.5, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 6.0 m
      [84.0, 76.1, 74.4, 74.9, 70.8, 67.3, null, null, null, null, null, null, null, null, null, null, null], // 半径 7.0 m
      [75.0, 68.2, 70.3, 67.0, 64.7, 64.4, null, null, null, null, null, null, null, null, null, null, null], // 半径 8.0 m
      [66.0, 63.2, 65.0, 63.6, 60.4, 60.8, 57.2, null, null, null, null, null, null, null, null, null, null], // 半径 9.0 m
      [58.5, 56.2, 57.8, 58.5, 55.0, 56.3, 54.1, 42.0, null, null, null, null, null, null, null, null, null], // 半径 10.0 m
      [null, 47.3, 47.0, 47.5, 48.0, 48.9, 49.7, 40.0, 35.0, null, null, null, null, null, null, null, null], // 半径 12.0 m
      [null, 40.1, 38.6, 40.0, 40.0, 40.8, 41.6, 36.0, 33.0, 22.7, null, null, null, null, null, null, null], // 半径 14.0 m
      [null, null, 33.9, 34.6, 33.9, 34.8, 35.5, 34.7, 30.8, 22.7, 17.9, null, null, null, null, null, null], // 半径 16.0 m
      [null, null, 29.8, 29.8, 29.5, 30.0, 30.8, 31.4, 27.0, 22.7, 17.9, 14.3, null, null, null, null, null], // 半径 18.0 m
      [null, null, 23.9, 25.9, 26.8, 26.2, 26.9, 27.6, 24.3, 22.0, 17.9, 14.3, 11.6, null, null, null, null], // 半径 20.0 m
      [null, null, null, 22.8, 23.6, 23.4, 23.8, 24.5, 21.3, 19.8, 17.9, 14.3, 11.6, 9.7, 8.9, null, null], // 半径 22.0 m
      [null, null, null, 19.9, 21.0, 20.6, 21.1, 21.8, 18.5, 17.1, 17.9, 14.3, 11.6, 9.7, 8.9, 7.6, null], // 半径 24.0 m
      [null, null, null, null, 18.7, 19.0, 19.4, 19.6, 17.1, 15.6, 16.0, 14.3, 11.6, 9.7, 8.9, 7.5, 7.3], // 半径 26.0 m
      [null, null, null, null, 16.7, 17.2, 17.1, 17.7, 15.8, 14.9, 13.8, 13.9, 11.6, 9.7, 8.9, 7.5, 7.2], // 半径 28.0 m
      [null, null, null, null, null, 15.7, 15.8, 16.0, 14.0, 12.8, 12.6, 13.0, 11.6, 9.7, 8.9, 7.5, 7.1], // 半径 30.0 m
      [null, null, null, null, null, 14.5, 14.4, 14.5, 12.9, 11.6, 11.8, 11.1, 10.9, 9.7, 8.9, 7.5, 7.0], // 半径 32.0 m
      [null, null, null, null, null, null, 13.7, 13.2, 11.6, 10.8, 10.6, 10.1, 9.8, 9.7, 8.9, 7.2, 6.8], // 半径 34.0 m
      [null, null, null, null, null, null, 12.6, 12.0, 10.6, 9.8, 9.6, 9.2, 9.1, 8.6, 8.9, 7.0, 6.7], // 半径 36.0 m
      [null, null, null, null, null, null, 11.2, 10.9, 9.9, 9.1, 8.8, 8.4, 8.2, 8.1, 8.2, 6.8, 6.6], // 半径 38.0 m
      [null, null, null, null, null, null, null, 9.8, 9.2, 8.1, 8.1, 7.6, 7.5, 7.9, 7.3, 6.6, 6.5], // 半径 40.0 m
      [null, null, null, null, null, null, null, 8.8, 8.2, 7.4, 7.6, 7.0, 6.8, 6.9, 6.8, 6.5, 6.4], // 半径 42.0 m
      [null, null, null, null, null, null, null, null, 7.3, 6.8, 6.9, 6.5, 6.4, 6.2, 6.1, 5.9, 5.8], // 半径 44.0 m
      [null, null, null, null, null, null, null, null, 6.6, 6.2, 6.0, 6.1, 5.9, 5.9, 5.6, 5.5, 5.7], // 半径 46.0 m
      [null, null, null, null, null, null, null, null, null, 5.5, 5.7, 5.7, 5.2, 5.4, 5.1, 5.2, 5.3], // 半径 48.0 m
      [null, null, null, null, null, null, null, null, null, 4.8, 5.1, 5.0, 4.9, 4.8, 4.8, 4.8, 4.7], // 半径 50.0 m
      [null, null, null, null, null, null, null, null, null, 4.3, 4.5, 4.5, 4.5, 4.3, 4.6, 4.3, 4.2], // 半径 52.0 m
      [null, null, null, null, null, null, null, null, null, 3.8, 4.0, 4.1, 4.2, 4.2, 4.3, 3.9, 3.7], // 半径 54.0 m
      [null, null, null, null, null, null, null, null, null, 3.5, 3.4, 3.8, 3.9, 4.0, 4.0, 3.6, 3.4], // 半径 56.0 m
      [null, null, null, null, null, null, null, null, null, null, 3.4, 3.3, 3.7, 3.6, 3.7, 3.3, 3.2], // 半径 58.0 m
      [null, null, null, null, null, null, null, null, null, null, 3.1, 3.0, 3.2, 3.3, 3.3, 3.1, 3.1], // 半径 60.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 2.7, 2.8, 3.1, 2.8, 2.9, 2.8], // 半径 62.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 2.5, 2.7, 2.8, 2.7, 2.6, 2.5], // 半径 64.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 2.4, 2.5, 2.6, 2.3, 2.2], // 半径 66.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 2.0, 2.2, 2.3, 2.2, 2.2], // 半径 68.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 1.9, 2.0, 2.0, 1.9], // 半径 70.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 1.6, 1.7, 1.7, 1.6], // 半径 72.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, null, 1.4, 1.5, 1.3], // 半径 74.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 1.1], // 半径 76.0 m
    ],
  ),
  LoadChart(
    tonnage: 300, model: '三一 STC3000C8-8', condition: '支腿全伸100% · 360° · 配重 73.5t',
    source: 'https://cos-www.sanygroup.com/2024/07/19/STC3000C8-8单行本中文版20240711.pdf',
    booms: [15.1, 20.1, 25.1, 30.0, 35.0, 40.0, 44.6, 49.6, 54.5, 59.5, 64.5, 69.4, 74.4, 79.3, 84.0, 85.7, 88.3, 90.0],
    radii: [2.5, 3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 6.5, 7.0, 7.5, 8.0, 9.0, 10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 24.0, 26.0, 28.0, 30.0, 32.0, 34.0, 36.0, 38.0, 40.0, 42.0, 44.0, 46.0, 48.0, 50.0, 52.0, 54.0, 56.0, 58.0, 60.0, 62.0, 64.0, 66.0, 68.0, 70.0],
    rows: [
      [300.0, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 2.5 m
      [247.0, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.0 m
      [163.4, 144.0, 144.0, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 3.5 m
      [150.7, 141.0, 133.8, 118.4, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 4.0 m
      [139.6, 139.3, 130.7, 117.6, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 4.5 m
      [130.0, 129.7, 124.8, 111.0, 99.0, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 5.0 m
      [121.5, 121.2, 118.2, 107.1, 98.9, null, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 5.5 m
      [114.0, 113.7, 111.1, 106.1, 96.8, 83.9, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 6.0 m
      [107.2, 106.9, 105.9, 102.4, 96.7, 87.0, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 6.5 m
      [101.2, 100.9, 99.8, 96.1, 90.7, 86.5, null, null, null, null, null, null, null, null, null, null, null, null], // 半径 7.0 m
      [95.7, 95.4, 94.4, 91.3, 88.1, 84.8, 79.6, null, null, null, null, null, null, null, null, null, null, null], // 半径 7.5 m
      [90.7, 90.4, 89.4, 88.2, 86.0, 82.8, 79.0, null, null, null, null, null, null, null, null, null, null, null], // 半径 8.0 m
      [83.4, 81.8, 82.1, 81.2, 81.8, 76.6, 71.2, 60.0, null, null, null, null, null, null, null, null, null, null], // 半径 9.0 m
      [73.1, 72.8, 73.3, 72.1, 72.8, 73.3, 68.3, 53.7, null, null, null, null, null, null, null, null, null, null], // 半径 10.0 m
      [null, 58.4, 58.9, 57.7, 58.5, 59.5, 60.5, 48.5, 45.7, 31.3, null, null, null, null, null, null, null, null], // 半径 12.0 m
      [null, 49.7, 48.6, 48.9, 48.3, 49.2, 50.2, 42.4, 37.3, 31.3, 25.0, 19.8, null, null, null, null, null, null], // 半径 14.0 m
      [null, 41.9, 40.9, 41.7, 40.6, 41.5, 42.5, 37.4, 31.7, 31.3, 25.0, 19.8, 16.1, null, null, null, null, null], // 半径 16.0 m
      [null, null, 35.0, 35.7, 35.1, 35.6, 36.5, 33.7, 28.7, 27.0, 25.0, 19.8, 16.1, 13.1, 10.9, 10.4, 9.5, null], // 半径 18.0 m
      [null, null, 31.2, 30.9, 30.5, 30.8, 31.7, 31.1, 25.4, 23.7, 23.7, 19.8, 16.1, 13.1, 10.9, 10.4, 9.5, 8.8], // 半径 20.0 m
      [null, null, null, 27.0, 27.2, 26.9, 27.8, 27.8, 21.8, 21.1, 21.3, 19.4, 16.1, 13.0, 10.9, 10.4, 9.5, 8.8], // 半径 22.0 m
      [null, null, null, 23.8, 24.7, 23.9, 24.6, 25.3, 19.9, 19.1, 18.3, 18.8, 16.1, 12.9, 10.9, 10.4, 9.5, 8.6], // 半径 24.0 m
      [null, null, null, null, 21.9, 21.7, 21.8, 22.7, 18.2, 17.7, 16.4, 18.2, 16.1, 12.8, 10.9, 10.4, 9.5, 8.6], // 半径 26.0 m
      [null, null, null, null, 19.2, 19.9, 19.2, 20.2, 16.9, 15.5, 14.9, 15.7, 15.2, 12.7, 10.9, 10.4, 9.5, 8.5], // 半径 28.0 m
      [null, null, null, null, 16.8, 17.9, 18.6, 17.8, 14.7, 13.4, 13.7, 13.4, 15.0, 12.7, 10.9, 10.4, 9.5, 8.5], // 半径 30.0 m
      [null, null, null, null, null, 15.9, 17.0, 15.7, 13.4, 12.6, 12.2, 12.4, 13.4, 12.6, 10.9, 10.4, 9.5, 8.5], // 半径 32.0 m
      [null, null, null, null, null, 14.1, 15.2, 14.0, 12.2, 11.6, 10.9, 11.6, 11.9, 12.5, 10.9, 10.1, 9.5, 8.5], // 半径 34.0 m
      [null, null, null, null, null, null, 13.6, 12.4, 11.2, 10.3, 9.8, 10.4, 10.5, 11.6, 10.9, 10.1, 9.5, 8.5], // 半径 36.0 m
      [null, null, null, null, null, null, 12.2, 11.0, 10.1, 9.3, 8.9, 9.2, 9.4, 10.2, 10.9, 10.1, 9.0, 8.5], // 半径 38.0 m
      [null, null, null, null, null, null, null, 9.8, 9.4, 8.5, 8.2, 8.0, 8.6, 9.0, 10.0, 10.1, 9.0, 8.5], // 半径 40.0 m
      [null, null, null, null, null, null, null, 8.7, 8.3, 7.6, 7.5, 7.5, 8.1, 8.2, 9.0, 9.3, 9.0, 8.5], // 半径 42.0 m
      [null, null, null, null, null, null, null, 5.7, 7.4, 6.8, 6.7, 6.7, 7.1, 7.6, 8.1, 8.3, 8.3, 8.2], // 半径 44.0 m
      [null, null, null, null, null, null, null, null, 7.0, 6.4, 6.2, 6.0, 6.2, 6.7, 7.3, 7.4, 7.5, 7.3], // 半径 46.0 m
      [null, null, null, null, null, null, null, null, 6.2, 6.0, 5.6, 5.7, 5.8, 6.3, 6.4, 6.6, 6.6, 6.5], // 半径 48.0 m
      [null, null, null, null, null, null, null, null, null, 5.6, 5.1, 5.4, 5.5, 5.7, 5.7, 5.8, 5.9, 5.7], // 半径 50.0 m
      [null, null, null, null, null, null, null, null, null, 5.0, 4.8, 4.7, 4.9, 5.1, 5.0, 5.2, 5.2, 5.0], // 半径 52.0 m
      [null, null, null, null, null, null, null, null, null, null, 4.4, 4.5, 4.5, 4.7, 4.4, 4.5, 4.6, 4.4], // 半径 54.0 m
      [null, null, null, null, null, null, null, null, null, null, 4.2, 4.3, 4.0, 4.5, 3.8, 4.0, 4.0, 3.8], // 半径 56.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 4.1, 3.6, 4.0, 3.3, 3.4, 3.5, 3.3], // 半径 58.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 3.7, 3.3, 3.5, 2.8, 2.9, 3.0, 2.8], // 半径 60.0 m
      [null, null, null, null, null, null, null, null, null, null, null, 3.4, 3.0, 3.0, 2.3, 2.5, 2.5, 2.3], // 半径 62.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 2.8, 2.6, 1.9, 2.0, 2.1, 1.9], // 半径 64.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, 2.6, 2.2, 1.5, 1.6, 1.7, 1.5], // 半径 66.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 1.8, 1.1, 1.2, 1.3, 1.1], // 半径 68.0 m
      [null, null, null, null, null, null, null, null, null, null, null, null, null, 1.4, null, 0.9, 0.9, null], // 半径 70.0 m
    ],
  ),
];


LoadChart chartFor(int tonnage) =>
    kCharts.firstWhere((c) => c.tonnage == tonnage, orElse: () => kCharts.first);

/// 表内格值（查表口径）：同列随半径取累计最小值，
/// 防止原表个别非单调印刷格把额定算大（与网页版一致）；显示表仍为原值。
double? _cellCap(LoadChart chart, int row, int col) {
  double? best;
  for (int i = 0; i <= row; i++) {
    final v = chart.rows[i][col];
    if (v != null && (best == null || v < best)) best = v;
  }
  // 本行本列为空格时无额定值，不能用上面行的值顶替
  return chart.rows[row][col] == null ? null : best;
}

/// 查性能表：半径/臂长在表内双线性插值；
/// 半径小于表首行时按首行（与网页版一致），半径超出表最大行、
/// 臂长超出表列范围或落入空格区返回 null（厂家表无此工况，不能外推）。
double? lookupChart(LoadChart chart, {required double radius, required double boom}) {
  if (radius > chart.radii.last) return null;
  if (boom < chart.booms.first || boom > chart.booms.last) return null;
  final r = radius < chart.radii.first ? chart.radii.first : radius;
  int bracket(List<double> xs, double v) {
    for (int i = 0; i < xs.length - 1; i++) {
      if (v <= xs[i + 1]) return i;
    }
    return xs.length - 2;
  }

  final ri = bracket(chart.radii, r);
  final bi = bracket(chart.booms, boom);
  final r0 = chart.radii[ri], r1 = chart.radii[ri + 1];
  final b0 = chart.booms[bi], b1 = chart.booms[bi + 1];
  final tr = r1 == r0 ? 0.0 : (r - r0) / (r1 - r0);
  final tb = b1 == b0 ? 0.0 : (boom - b0) / (b1 - b0);
  final v00 = _cellCap(chart, ri, bi), v01 = _cellCap(chart, ri, bi + 1);
  final v10 = _cellCap(chart, ri + 1, bi), v11 = _cellCap(chart, ri + 1, bi + 1);
  // 恰好落在表内节点/边上时，只要求用到的格子有值
  double? lerp(double? a, double? b, double t) {
    if (t == 0) return a;
    if (t == 1) return b;
    if (a == null || b == null) return null;
    return a + (b - a) * t;
  }

  final top = lerp(v00, v01, tb);
  final bottom = lerp(v10, v11, tb);
  final cap = lerp(top, bottom, tr);
  if (cap == null) return null;
  return math.min(cap, chart.tonnage.toDouble());
}

/// 推荐吨位（与网页版口径一致）：按当前半径逐档查表，
/// 臂长取当前臂长与该档臂长范围的交集（不够长则加长到能跨过半径），
/// 推荐最小的能吊吨位级（负载率 ≤85%）；都不够返回 null。
int? recommendedTonnage(
    {required double load, required double radius, required double boom}) {
  final r = math.max(3.0, radius);
  for (final chart in kCharts) {
    var b = math.max(boom, math.max(r + 2, chart.booms.first));
    b = math.min(b, chart.booms.last);
    if (b <= r + 0.5) continue;
    final cap = lookupChart(chart, radius: r, boom: b);
    if (cap != null && cap >= load / 0.85) return chart.tonnage;
  }
  return null;
}

// ---------- 几何 ----------
class Pt {
  const Pt(this.x, this.y);
  final double x;
  final double y;
  Pt operator +(Pt o) => Pt(x + o.x, y + o.y);
}

enum WorkMode { main, jib, tower } // 主臂 / 主臂+副臂 / 主臂+塔臂

const double kCanvasBottomMargin = 86; // 画布底部留给跨距尺寸线与车尾标注

class Obstacle {
  bool enabled;
  double height;
  double distance; // 近侧边缘距回转中心的水平距离（m）
  Obstacle({required this.enabled, required this.height, required this.distance});
  static const double width = 4; // 障碍物宽度固定 4 m
  double get centerX => distance + width / 2; // 障碍物中心坐标（m）
  double get nearX => distance; // 靠吊车一侧边缘坐标（m），即中心 - 宽度/2
}

class CraneHomePage extends StatefulWidget {
  const CraneHomePage({super.key});

  @override
  State<CraneHomePage> createState() => _CraneHomePageState();
}

class _CraneHomePageState extends State<CraneHomePage> {
  int tonnage = 12;
  WorkMode mode = WorkMode.main;
  double boomLen = 22.6; // 主臂长度（m，默认取 JPC120G 表一列）
  double boomAngle = 65; // 主臂角度（°）
  double pivotDist = 0; // 绞轴距离（m，距回转中心）
  double pivotHeight = 2; // 绞轴高度（m）
  double loadWeight = 2; // 吊物重量（t）
  final Obstacle obstacle = Obstacle(enabled: true, height: 10, distance: 8);
  int gridSize = 50; // 网格尺寸 50/100/150/250
  bool autoZoom = true;
  // 图上标注开关
  bool showCoord = true, showTrack = true, showAngle = true;
  bool showDims = true, showSpacing = true;

  LoadChart get chart => chartFor(tonnage);
  double get minBoom => chart.booms.first;
  double get maxBoom => chart.booms.last;

  Pt get pivot => Pt(pivotDist, pivotHeight);
  Pt get boomTip {
    final rad = boomAngle * math.pi / 180;
    return pivot + Pt(boomLen * math.cos(rad), boomLen * math.sin(rad));
  }

  /// 吊钩点：副臂/塔臂只做几何推演，吊钩在副臂/塔臂末端正下方。
  Pt get hookPoint {
    final tip = boomTip;
    switch (mode) {
      case WorkMode.main:
        return tip;
      case WorkMode.jib:
        final rad = (boomAngle - 15) * math.pi / 180; // 副臂与主臂夹角示意
        return tip + Pt(7 * math.cos(rad), 7 * math.sin(rad));
      case WorkMode.tower:
        final rad = 30 * math.pi / 180; // 塔臂副臂仰角示意
        return tip + Pt(6 * math.cos(rad), 6 * math.sin(rad));
    }
  }

  double get workRadius => hookPoint.x;
  double get liftHeight => hookPoint.y;

  List<Obstacle> get activeObstacles =>
      obstacle.enabled ? [obstacle] : const [];

  /// 间距：吊臂到障碍物靠吊车一侧顶部边角的带符号垂直距离
  /// （与网页版定稿口径一致；边角坐标 nearX = 中心 - 宽度/2，
  /// 本 App 障碍物距离参数即近边距回转中心，故 nearX = distance）。
  /// 正=有间隙，负=吊臂线压进障碍物靠车侧（抗臂）。
  double? get clearance {
    if (activeObstacles.isEmpty) return null;
    final o = activeObstacles.first;
    final rad = boomAngle * math.pi / 180;
    return (o.nearX - pivotDist) * math.sin(rad) -
        (o.height - pivotHeight) * math.cos(rad);
  }

  // 跨距（见图上尺寸线与测量面板）：
  // 有障碍物时分两段：吊车（回转中心 0）→ 障碍物中心 o.centerX，
  // 障碍物中心 o.centerX → 吊物（吊钩垂线 hookPoint.x），未跨过中心为负；
  // 障碍物关闭时显示一段：吊车（0）→ 吊物（hookPoint.x），
  // 数值即工作半径。

  double? get rated =>
      lookupChart(chart, radius: workRadius, boom: boomLen);

  void _setBoom(double len, double angle) {
    setState(() {
      boomLen = len.clamp(minBoom, maxBoom);
      boomAngle = angle.clamp(10, 85);
    });
  }

  String fmt(double v, [int digits = 2]) {
    var s = v.toStringAsFixed(digits);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final r = rated;
    final loadRate = (r != null && r > 0) ? loadWeight / r : null;
    final clear = clearance;
    // 结论判定
    String verdict;
    Color verdictColor;
    String advice;
    if (clear != null && clear < 0) {
      verdict = '不能这样吊';
      verdictColor = Colors.red;
      advice = '吊臂会碰障碍物靠车一侧（抗臂），间距 ${fmt(clear)} m。抬高角度、加长主臂或把车挪远。';
    } else if (r == null) {
      verdict = '不能这样吊';
      verdictColor = Colors.red;
      advice = '厂家表无此工况（${chart.model}，半径 ${fmt(workRadius)} m / 臂长 ${fmt(boomLen)} m），不能外推。减小半径或换臂长再试。'
          '${tonnage == 12 ? '注意：12 吨表为半伸支腿、正侧方/正后方，无前方数值。' : ''}';
    } else if (loadWeight > r) {
      verdict = '不能这样吊';
      verdictColor = Colors.red;
      advice = '超载：吊物 ${fmt(loadWeight)} t 大于额定 ${fmt(r)} t。减小半径、减轻吊物或换大吨位。';
    } else if ((loadRate ?? 0) > 0.85 || (clear != null && clear < 0.5)) {
      verdict = '谨慎作业';
      verdictColor = Colors.orange;
      advice = (loadRate ?? 0) > 0.85
          ? '负载率已超 85%，留足余量，慢起慢落。'
          : '吊臂离障碍物不足 0.5 m，注意摆动和挠度。';
    } else {
      verdict = '可以吊';
      verdictColor = Colors.green;
      advice = '在额定范围内，仍须核对本车厂家表与力矩限制器。'
          '${tonnage == 12 ? '12 吨按 JPC120G 半伸支腿 4.4m、正侧方/正后方表算。' : ''}';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('吊车模拟')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // 标注开关
          Wrap(
            spacing: 6,
            children: [
              _toggleChip('坐标', showCoord, (v) => setState(() => showCoord = v)),
              _toggleChip('轨迹', showTrack, (v) => setState(() => showTrack = v)),
              _toggleChip('角度', showAngle, (v) => setState(() => showAngle = v)),
              _toggleChip('长宽', showDims, (v) => setState(() => showDims = v)),
              _toggleChip('间距', showSpacing, (v) => setState(() => showSpacing = v)),
            ],
          ),
          const SizedBox(height: 8),
          // 坐标网格侧视图（可拖臂端）
          _buildCanvas(),
          const SizedBox(height: 8),
          const Text('工况', style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 6,
            children: [
              ChoiceChip(
                label: const Text('主臂'),
                selected: mode == WorkMode.main,
                onSelected: (_) => setState(() => mode = WorkMode.main),
              ),
              ChoiceChip(
                label: const Text('主臂+副臂'),
                selected: mode == WorkMode.jib,
                onSelected: (_) => setState(() => mode = WorkMode.jib),
              ),
              ChoiceChip(
                label: const Text('主臂+塔臂'),
                selected: mode == WorkMode.tower,
                onSelected: (_) => setState(() => mode = WorkMode.tower),
              ),
            ],
          ),
          if (mode != WorkMode.main)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('副臂/塔臂只做几何推演，额定起重量仍按主臂表。',
                  style: TextStyle(color: Colors.orange, fontSize: 12)),
            ),
          const SizedBox(height: 12),
          // 吨位选择（下拉列表）
          Row(
            children: [
              const Text('吨位', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<int>(
                    value: tonnage,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final t in [12, 25, 50, 80, 100, 130, 200, 300])
                        DropdownMenuItem(value: t, child: Text('$t 吨')),
                    ],
                    onChanged: (t) {
                      if (t == null) return;
                      setState(() {
                        tonnage = t;
                        boomLen = boomLen.clamp(minBoom, maxBoom);
                      });
                      // 性能表横向滚动定位到当前臂长列附近
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!_tableScroll.hasClients) return;
                        final target = (_nearestCol() - 2) * 52.0;
                        _tableScroll.jumpTo(target.clamp(
                            0.0, _tableScroll.position.maxScrollExtent));
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 结果仪表盘（紧跟吨位选择、性能表之前）：负载率条 + 3×2 数值卡
          _buildDashboard(
            ratedValue: r,
            loadRate: loadRate,
            verdict: verdict,
            verdictColor: verdictColor,
            advice: advice,
          ),
          const SizedBox(height: 12),
          // 性能表区块常驻显示：各吨位显示对应车型完整表
          Text(
              '$tonnage 吨性能表（${chart.model} · ${chart.condition}，单位 t，— = 无额定值）',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          _buildTable(),
          const SizedBox(height: 4),
          Text(
            tonnage == 12
                ? '来源：你提供的 JPC120G 性能表照片（原表 kg 已换算为 t）。'
                    '此表为半伸支腿 4.4m、正侧方/正后方，无前方作业数值，支腿全伸时不能套用。'
                : '来源：三一官网该车型单行本主臂表：${chart.source}',
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          // 参数步进器
          _stepper('主臂臂长', boomLen, 'm', 0.5, (v) => _setBoom(v, boomAngle)),
          _stepper('主臂角度', boomAngle, '°', 1, (v) => _setBoom(boomLen, v)),
          _stepper('绞轴距离', pivotDist, 'm', 0.1,
              (v) => setState(() => pivotDist = v.clamp(-2, 3))),
          _stepper('绞轴高度', pivotHeight, 'm', 0.1,
              (v) => setState(() => pivotHeight = v.clamp(0.5, 5))),
          _stepper('吊物重量', loadWeight, 't', 0.5,
              (v) => setState(() => loadWeight = v.clamp(0.1, 300))),
          _obstacleControls(obstacle),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text('网格尺寸', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              for (final g in [50, 100, 150, 250])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('$g'),
                    selected: gridSize == g,
                    onSelected: (_) => setState(() => gridSize = g),
                  ),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('自动缩放'),
            value: autoZoom,
            onChanged: (v) => setState(() => autoZoom = v),
          ),
          const SizedBox(height: 12),
          const Text(
            '安全提示：12 吨为 JPC120G 半伸支腿 4.4m、正侧方/正后方表（无前方数值，'
            '全伸支腿不能套用）；25–300 吨为三一对应车型主臂表（支腿全伸 100%、'
            '360°、最大配重），代表车型与实际车辆可能不同。数值含吊钩吊具重量，'
            '正式作业以本车铭牌/厂家性能表和力矩限制器为准；'
            '本推演未考虑吊臂挠度、风载与地面沉降。',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  /// 结果仪表盘：负载率条（85% 警戒刻度）+ 3×2 数值卡 + 建议。
  /// 数值口径：额定=当前吨位查表值，负载率=吊物/额定，
  /// 起升高度/工作半径与测量面板一致（吊钩点坐标）。
  /// 推荐吨位：逐档查表，推荐最小的能吊吨位级（负载率≤85%，
  /// 与网页版口径一致）；都不够显示「需更大吨位」。
  Widget _buildDashboard({
    required double? ratedValue,
    required double? loadRate,
    required String verdict,
    required Color verdictColor,
    required String advice,
  }) {
    final pctText =
        loadRate == null ? '—' : '${(loadRate * 100).toStringAsFixed(0)}%';
    final ratedText =
        ratedValue == null ? '无此工况' : '${fmt(ratedValue)} t';
    final barColor = loadRate == null
        ? Colors.grey
        : loadRate > 1
            ? Colors.red
            : loadRate > 0.85
                ? Colors.orange
                : Colors.green;
    final recTonnage = recommendedTonnage(
        load: loadWeight, radius: workRadius, boom: boomLen);
    final recommended = recTonnage == null ? '需更大吨位' : '$recTonnage 吨级';
    final loadRateColor = loadRate == null
        ? Colors.black87
        : loadRate > 1
            ? Colors.red
            : loadRate > 0.85
                ? Colors.orange
                : Colors.green.shade800;

    Widget statCard(String value, String label, {Color? valueColor}) {
      return Expanded(
        child: Container(
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.black12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value,
                    style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: valueColor ?? Colors.black87)),
              ),
              const SizedBox(height: 2),
              Text(label,
                  style:
                      const TextStyle(fontSize: 11.5, color: Colors.black54)),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F7FB),
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '负载率 $pctText　吊物 ${fmt(loadWeight)}t / '
                  '额定(查表) ${ratedValue == null ? '无此工况' : '${fmt(ratedValue)}t'}',
                  style: const TextStyle(fontSize: 13.5),
                ),
              ),
              Text(verdict,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: verdictColor)),
            ],
          ),
          const SizedBox(height: 8),
          // 负载率条：按百分比填充，超 100% 封顶满格；85% 处警戒刻度
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final frac = (loadRate ?? 0).clamp(0.0, 1.0);
              return Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      Container(
                        height: 12,
                        width: w * frac,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      Positioned(
                        left: w * 0.85 - 1,
                        child: Container(
                            width: 2, height: 12, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 16,
                    child: Stack(
                    children: [
                      const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('0%',
                              style: TextStyle(
                                  fontSize: 10.5, color: Colors.black54))),
                      Positioned(
                        left: w * 0.85 - 22,
                        child: const Text('85% 警戒',
                            style: TextStyle(
                                fontSize: 10.5, color: Colors.black54)),
                      ),
                      const Align(
                          alignment: Alignment.centerRight,
                          child: Text('100%',
                              style: TextStyle(
                                  fontSize: 10.5, color: Colors.black54))),
                    ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Row(children: [
            statCard(ratedText, '额定起重量(查表)'),
            statCard(pctText, '负载率', valueColor: loadRateColor),
            statCard('${fmt(boomAngle, 1)}°', '主臂角度'),
          ]),
          Row(children: [
            statCard('${fmt(liftHeight, 1)} m', '起升高度'),
            statCard('${fmt(workRadius, 1)} m', '工作半径'),
            statCard(recommended, '推荐吨位',
                valueColor: Colors.deepOrange),
          ]),
          const SizedBox(height: 6),
          Text(advice, style: const TextStyle(fontSize: 12.5)),
        ],
      ),
    );
  }

  Widget _toggleChip(String label, bool value, ValueChanged<bool> onChanged) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
    );
  }

  /// 「－ 数字 ＋」步进器，长按一次跳 5 步。
  Widget _stepper(String label, double value, String unit, double step,
      ValueChanged<double> onChanged) {
    Widget btn(IconData icon, double delta) {
      return InkWell(
        onTap: () => onChanged(value + delta),
        onLongPress: () => onChanged(value + delta * 5),
        child: Container(
          width: 44,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          btn(Icons.remove, -step),
          SizedBox(
            width: 92,
            child: Text('${fmt(value)} $unit',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16)),
          ),
          btn(Icons.add, step),
        ],
      ),
    );
  }

  Widget _obstacleControls(Obstacle o) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('障碍物',
              style: TextStyle(fontWeight: FontWeight.bold)),
          value: o.enabled,
          onChanged: (v) => setState(() => o.enabled = v),
        ),
        if (o.enabled) ...[
          _stepper('障碍物高度', o.height, 'm', 0.5,
              (v) => setState(() => o.height = v.clamp(0.5, 100))),
          _stepper('障碍物距离', o.distance, 'm', 0.5,
              (v) => setState(() => o.distance = v.clamp(0, 200))),
        ],
      ],
    );
  }

  final ScrollController _tableScroll = ScrollController();

  int _nearestCol() {
    var best = 0;
    for (int i = 1; i < chart.booms.length; i++) {
      if ((chart.booms[i] - boomLen).abs() < (chart.booms[best] - boomLen).abs()) {
        best = i;
      }
    }
    return best;
  }

  /// 性能表：半径列固定在左侧，臂长列横向滚动；
  /// 当前工况格黄色高亮，能吊当前吊物的格加粗，12 吨表底带倍率行。
  Widget _buildTable() {
    final c = chart;
    int nearest(List<double> xs, double v) {
      var best = 0;
      for (int i = 1; i < xs.length; i++) {
        if ((xs[i] - v).abs() < (xs[best] - v).abs()) best = i;
      }
      return best;
    }

    final curRow = nearest(c.radii, workRadius);
    final curCol = _nearestCol();
    Widget cell(String text,
        {bool header = false, bool current = false, bool bold = false}) {
      return Container(
        width: 52,
        padding: const EdgeInsets.symmetric(vertical: 4),
        color: current
            ? Colors.amber.shade300
            : header
                ? Colors.grey.shade200
                : null,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: (header || bold || current) ? FontWeight.bold : null,
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 固定半径列
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cell('半径\\臂长', header: true),
            for (int i = 0; i < c.radii.length; i++)
              cell(fmt(c.radii[i]), header: true, current: i == curRow),
            if (c.reeving != null) cell('倍率', header: true),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _tableScroll,
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  for (int j = 0; j < c.booms.length; j++)
                    cell(fmt(c.booms[j]),
                        header: true, current: j == curCol),
                ]),
                for (int i = 0; i < c.radii.length; i++)
                  Row(children: [
                    for (int j = 0; j < c.booms.length; j++)
                      cell(
                        c.rows[i][j] == null ? '—' : fmt(c.rows[i][j]!),
                        current: i == curRow && j == curCol,
                        bold: c.rows[i][j] != null &&
                            c.rows[i][j]! >= loadWeight,
                      ),
                  ]),
                if (c.reeving != null)
                  Row(children: [
                    for (final v in c.reeving!) cell('$v', header: true),
                  ]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 视图范围（世界坐标，单位 m）：x 从 -9 起，y 从 0 起。
  ({double xMax, double yMax}) get viewBounds {
    if (!autoZoom) {
      return (xMax: gridSize - 9.0, yMax: gridSize * 0.75);
    }
    var xMax = math.max(hookPoint.x, boomTip.x) + 6;
    var yMax = math.max(hookPoint.y, boomTip.y) + 5;
    for (final o in activeObstacles) {
      xMax = math.max(xMax, o.distance + Obstacle.width + 4);
      yMax = math.max(yMax, o.height + 5);
    }
    return (xMax: math.max(xMax, 30.0), yMax: math.max(yMax, 24.0));
  }

  Widget _buildCanvas() {
    final bounds = viewBounds;
    final clear = clearance;
    // 跨距：有障碍物时两段（吊车→障碍物中心→吊物）；
    // 障碍物关闭时一段（吊车→吊物，数值即工作半径）。
    final spanLines = activeObstacles.isEmpty
        ? '吊车→吊物距离 ${fmt(hookPoint.x)} m'
        : activeObstacles
            .map((o) => '跨距 吊车→中心 ${fmt(o.centerX)} m；'
                '中心→吊物 ${fmt(hookPoint.x - o.centerX)} m')
            .join('\n');
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black26),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFFF7FAFC),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, 392);
          final scale = math.min(size.width / (bounds.xMax + 9),
              (size.height - kCanvasBottomMargin) / bounds.yMax);
          Pt toWorld(Offset local) {
            final x = local.dx / scale - 9;
            final y = (size.height - kCanvasBottomMargin - local.dy) / scale;
            return Pt(x, y);
          }

          return Stack(
            children: [
              GestureDetector(
                onPanStart: (d) => _dragTip(toWorld(d.localPosition)),
                onPanUpdate: (d) => _dragTip(toWorld(d.localPosition)),
                child: CustomPaint(
                  size: size,
                  painter: CranePainter(
                    pivot: pivot,
                    boomTip: boomTip,
                    hook: hookPoint,
                    boomLen: boomLen,
                    boomAngle: boomAngle,
                    mode: mode,
                    obstacles: activeObstacles,
                    xMax: bounds.xMax,
                    yMax: bounds.yMax,
                    showCoord: showCoord,
                    showTrack: showTrack,
                    showAngle: showAngle,
                    showDims: showDims,
                    showSpacing: showSpacing,
                    clearance: clear,
                  ),
                ),
              ),
              // 左上角测量结果（不拦截手势，面板下方仍可拖臂端）
              Positioned(
                top: 6,
                left: 6,
                child: IgnorePointer(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 262),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.88),
                      border: Border.all(color: Colors.black26),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '测量结果\n'
                      '起升高度 ${fmt(liftHeight)} m\n'
                      '工作半径 ${fmt(workRadius)} m\n'
                      '吊臂到靠车侧间距 ${clear == null ? '—' : '${fmt(clear)} m'}\n'
                      '$spanLines',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: (clear != null && clear < 0)
                            ? Colors.red
                            : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// 拖动臂端：按落点反算臂长/角度。
  void _dragTip(Pt world) {
    final dx = world.x - pivot.x;
    final dy = world.y - pivot.y;
    if (dx <= 0 && dy <= 0) return;
    final len = math.sqrt(dx * dx + dy * dy);
    final angle = math.atan2(dy, dx) * 180 / math.pi;
    _setBoom(len, angle);
  }
}

// ---------- 绘图 ----------
class CranePainter extends CustomPainter {
  CranePainter({
    required this.pivot,
    required this.boomTip,
    required this.hook,
    required this.boomLen,
    required this.boomAngle,
    required this.mode,
    required this.obstacles,
    required this.xMax,
    required this.yMax,
    required this.showCoord,
    required this.showTrack,
    required this.showAngle,
    required this.showDims,
    required this.showSpacing,
    required this.clearance,
  });

  final Pt pivot, boomTip, hook;
  final double boomLen, boomAngle, xMax, yMax;
  final WorkMode mode;
  final List<Obstacle> obstacles;
  final bool showCoord, showTrack, showAngle, showDims, showSpacing;
  final double? clearance;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
        size.width / (xMax + 9), (size.height - kCanvasBottomMargin) / yMax);
    Offset p(Pt w) => Offset(
        (w.x + 9) * scale, size.height - kCanvasBottomMargin - w.y * scale);

    final gridPaint = Paint()
      ..color = Colors.blueGrey.withOpacity(0.18)
      ..strokeWidth = 1;
    // 网格：每 5 m 一格
    for (double x = -5; x <= xMax; x += 5) {
      canvas.drawLine(p(Pt(x, 0)), p(Pt(x, yMax)), gridPaint);
      if (showCoord) _text(canvas, '${x.toInt()}', p(Pt(x, 0)) + const Offset(-6, 2), 9);
    }
    for (double y = 5; y <= yMax; y += 5) {
      canvas.drawLine(p(Pt(-9, y)), p(Pt(xMax, y)), gridPaint);
      if (showCoord) _text(canvas, '${y.toInt()}', p(Pt(-9, y)) + const Offset(2, -5), 9);
    }
    // 地面
    canvas.drawLine(
        p(const Pt(-9, 0)),
        p(Pt(xMax, 0)),
        Paint()
          ..color = Colors.black54
          ..strokeWidth = 1.5);

    // 障碍物
    for (final o in obstacles) {
      final rect = Rect.fromPoints(
          p(Pt(o.distance, o.height)), p(Pt(o.distance + Obstacle.width, 0)));
      canvas.drawRect(rect, Paint()..color = Colors.blueGrey.shade300);
      canvas.drawRect(
          rect,
          Paint()
            ..color = Colors.blueGrey.shade600
            ..style = PaintingStyle.stroke);
      if (showDims) {
        _text(canvas, '高 ${o.height.toStringAsFixed(1)}m',
            p(Pt(o.distance, o.height)) + const Offset(2, -14), 10);
        _text(canvas, '距 ${o.distance.toStringAsFixed(1)}m',
            p(Pt(o.distance, 0)) + const Offset(2, -14), 10);
      }
      if (showSpacing) {
        // 障碍物中心线（虚线）+ 中心坐标标记
        final centerPaint = Paint()
          ..color = Colors.purple.shade700
          ..strokeWidth = 1.2;
        for (double y = 0; y < o.height; y += 0.9) {
          canvas.drawLine(p(Pt(o.centerX, y)),
              p(Pt(o.centerX, math.min(y + 0.5, o.height))), centerPaint);
        }
        _text(
            canvas,
            '中心 ${o.centerX.toStringAsFixed(1)}',
            p(Pt(o.centerX, o.height)) + const Offset(-22, -28),
            10,
            color: Colors.purple.shade700);
      }
    }

    _drawTruck(canvas, p);

    // 轨迹弧（虚线）
    if (showTrack) {
      final arcRect = Rect.fromCircle(center: p(pivot), radius: boomLen * scale);
      _dashedArc(canvas, arcRect, -math.pi / 2, math.pi / 2,
          Paint()
            ..color = Colors.deepOrange.withOpacity(0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2);
    }

    // 吊臂（橙色）
    final boomPaint = Paint()
      ..color = const Color(0xFFF57C00)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p(pivot), p(boomTip), boomPaint);
    // 副臂/塔臂（几何示意）
    if (mode != WorkMode.main) {
      canvas.drawLine(
          p(boomTip),
          p(hook),
          Paint()
            ..color = const Color(0xFFFFB74D)
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round);
    }
    // 臂端圆点（可拖）
    canvas.drawCircle(p(boomTip), 7, Paint()..color = Colors.white);
    canvas.drawCircle(
        p(boomTip),
        7,
        Paint()
          ..color = const Color(0xFFF57C00)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);

    // 吊钩钢丝绳与吊物
    final hookTop = hook;
    final loadTopY = math.max(hook.y - 6, 1.2);
    canvas.drawLine(
        p(hookTop),
        p(Pt(hook.x, loadTopY)),
        Paint()
          ..color = Colors.black87
          ..strokeWidth = 1.2);
    final loadRect = Rect.fromPoints(
        p(Pt(hook.x - 1, loadTopY)), p(Pt(hook.x + 1, math.max(loadTopY - 1.6, 0.2))));
    canvas.drawRect(loadRect, Paint()..color = Colors.teal.shade400);
    canvas.drawRect(
        loadRect,
        Paint()
          ..color = Colors.teal.shade800
          ..style = PaintingStyle.stroke);

    // 角度标注
    if (showAngle) {
      final arcRect = Rect.fromCircle(center: p(pivot), radius: 3.2 * scale);
      canvas.drawArc(
          arcRect,
          -boomAngle * math.pi / 180,
          boomAngle * math.pi / 180,
          false,
          Paint()
            ..color = Colors.black54
            ..style = PaintingStyle.stroke);
      _text(canvas, '${boomAngle.toStringAsFixed(0)}°',
          p(pivot) + Offset(3.4 * scale, -1.2 * scale), 11);
    }
    // 长宽标注：臂长
    if (showDims) {
      final mid = Pt((pivot.x + boomTip.x) / 2, (pivot.y + boomTip.y) / 2);
      _text(canvas, '臂长 ${boomLen.toStringAsFixed(1)}m',
          p(mid) + const Offset(-18, -16), 11);
    }
    // 间距标注：障碍物靠吊车一侧顶部边角到吊臂的垂直虚线 + 边角标记
    if (showSpacing && clearance != null && obstacles.isNotEmpty) {
      final o = obstacles.first;
      final corner = Pt(o.nearX, o.height);
      // 边角在吊臂线段上的垂足
      final dx = boomTip.x - pivot.x, dy = boomTip.y - pivot.y;
      final len2 = dx * dx + dy * dy;
      var t = len2 == 0
          ? 0.0
          : ((corner.x - pivot.x) * dx + (corner.y - pivot.y) * dy) / len2;
      t = t.clamp(0.0, 1.0);
      final foot = Pt(pivot.x + dx * t, pivot.y + dy * t);
      final color = clearance! < 0 ? Colors.red : Colors.green.shade800;
      final dashPaint = Paint()
        ..color = color
        ..strokeWidth = 1.4;
      // 虚线：边角 -> 垂足
      final a = p(corner), b = p(foot);
      final segLen = (b - a).distance;
      if (segLen > 1) {
        final dir = (b - a) / segLen;
        for (double d = 0; d < segLen; d += 7) {
          canvas.drawLine(
              a + dir * d, a + dir * math.min(d + 4, segLen), dashPaint);
        }
      }
      // 边角标记点
      canvas.drawCircle(a, 3.5, Paint()..color = color);
      canvas.drawCircle(
          a,
          3.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2);
      _text(
        canvas,
        '间距 ${clearance!.toStringAsFixed(2)}m',
        p(corner) + const Offset(-4, -28),
        11,
        color: color,
      );
    }
    // 跨距尺寸线（随「间距」开关）：有障碍物时两段
    // 吊车(0) → 障碍物中心 → 吊物(吊钩垂线)；无障碍物时一段 吊车(0) → 吊物。
    final groundY = p(const Pt(0, 0)).dy;
    if (showSpacing) {
      String n(double v) =>
          v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2);
      if (obstacles.isEmpty) {
        final color = hook.x < 0 ? Colors.red : Colors.purple.shade700;
        final rowY = groundY + 24;
        final x0 = p(const Pt(0, 0)).dx;
        final xh = p(Pt(hook.x, 0)).dx;
        final linePaint = Paint()
          ..color = color
          ..strokeWidth = 1.4;
        final extPaint = Paint()
          ..color = color.withOpacity(0.45)
          ..strokeWidth = 1;
        // 引出线：回转中心 / 吊钩垂线
        for (final x in [x0, xh]) {
          canvas.drawLine(Offset(x, groundY + 3), Offset(x, rowY + 4), extPaint);
        }
        canvas.drawLine(Offset(x0, rowY), Offset(xh, rowY), linePaint);
        for (final x in [x0, xh]) {
          canvas.drawLine(Offset(x, rowY - 4), Offset(x, rowY + 4), linePaint);
        }
        final label = '吊车→吊物 ${n(hook.x)}m（0→${n(hook.x)}）';
        var lx = math.max(4.0, (x0 + xh) / 2 - 62);
        lx = math.min(lx, size.width - 132);
        _text(canvas, label, Offset(lx, rowY - 14), 10, color: color);
      }
      for (int i = 0; i < obstacles.length; i++) {
        final o = obstacles[i];
        final color = Colors.purple.shade700;
        final rowY = groundY + 24 + i * 26;
        final x0 = p(const Pt(0, 0)).dx;
        final xc = p(Pt(o.centerX, 0)).dx;
        final xh = p(Pt(hook.x, 0)).dx;
        final linePaint = Paint()
          ..color = color
          ..strokeWidth = 1.4;
        final extPaint = Paint()
          ..color = color.withOpacity(0.45)
          ..strokeWidth = 1;
        // 引出线：回转中心 / 障碍物中心 / 吊钩垂线
        for (final x in [x0, xc, xh]) {
          canvas.drawLine(Offset(x, groundY + 3), Offset(x, rowY + 4), extPaint);
        }
        // 第一段 吊车→中心，第二段 中心→吊物（未跨过中心时第二段反向、标红）
        canvas.drawLine(Offset(x0, rowY), Offset(xc, rowY), linePaint);
        final seg2 = hook.x - o.centerX;
        canvas.drawLine(
            Offset(xc, rowY),
            Offset(xh, rowY),
            Paint()
              ..color = seg2 < 0 ? Colors.red : color
              ..strokeWidth = 1.4);
        for (final x in [x0, xc, xh]) {
          canvas.drawLine(Offset(x, rowY - 4), Offset(x, rowY + 4), linePaint);
        }
        _text(canvas, '跨距', Offset(4, rowY - 6), 10, color: color);
        final label1 = '①0→${n(o.centerX)}：${n(o.centerX)}m';
        final label2 = '②${n(o.centerX)}→${n(hook.x)}：${n(seg2)}m';
        var lx1 = math.max(42.0, (x0 + xc) / 2 - 38);
        var lx2 = math.max(lx1 + 84, (xc + xh) / 2 - 38);
        lx2 = math.min(lx2, size.width - 92);
        lx1 = math.min(lx1, lx2 - 84);
        _text(canvas, label1, Offset(lx1, rowY - 14), 10, color: color);
        _text(canvas, label2, Offset(lx2, rowY - 14), 10,
            color: seg2 < 0 ? Colors.red : color);
      }
    }
    // 车尾尺寸标注（常驻）：车尾距回转中心 2 m
    final tailY = groundY + 76;
    canvas.drawLine(Offset(p(const Pt(0, 0)).dx, tailY),
        Offset(p(const Pt(2, 0)).dx, tailY), Paint()..color = Colors.black54);
    _text(canvas, '车尾距回转中心 2m',
        Offset(p(const Pt(2, 0)).dx + 4, tailY - 6), 10);
  }

  /// 车身：驾驶室在左、车尾在右，车尾距回转中心 2 m。
  void _drawTruck(Canvas canvas, Offset Function(Pt) p) {
    final body = Paint()..color = Colors.grey.shade700;
    // 底盘：x -6.4 ~ 2（车尾）
    canvas.drawRect(
        Rect.fromPoints(p(const Pt(-6.4, 1.15)), p(const Pt(2, 0.55))), body);
    // 驾驶室（左侧）
    canvas.drawRect(
        Rect.fromPoints(p(const Pt(-6.4, 2.6)), p(const Pt(-4.4, 1.15))),
        Paint()..color = Colors.blueGrey.shade500);
    canvas.drawRect(
        Rect.fromPoints(p(const Pt(-6.2, 2.45)), p(const Pt(-5.2, 1.7))),
        Paint()..color = Colors.lightBlue.shade100);
    // 转台与配重（配重在吊臂反侧，贴近车尾一端上方示意）
    canvas.drawRect(
        Rect.fromPoints(p(Pt(pivot.x - 1.1, pivot.y)), p(Pt(pivot.x + 0.7, 1.15))),
        Paint()..color = Colors.orange.shade800);
    canvas.drawRect(
        Rect.fromPoints(p(const Pt(1.15, 2.5)), p(const Pt(2, 1.15))),
        Paint()..color = Colors.grey.shade900);
    // 车轮
    for (final wx in [-5.4, -3.2, 0.4, 1.5]) {
      canvas.drawCircle(p(Pt(wx, 0.5)), 0.5 * _scaleOf(p), Paint()..color = Colors.black87);
      canvas.drawCircle(p(Pt(wx, 0.5)), 0.22 * _scaleOf(p), Paint()..color = Colors.grey.shade400);
    }
    // 支腿
    for (final ox in [-3.6, 1.2]) {
      canvas.drawLine(p(Pt(ox, 0.9)), p(Pt(ox, 0.08)),
          Paint()
            ..color = Colors.black54
            ..strokeWidth = 3);
      canvas.drawLine(p(Pt(ox - 0.35, 0.08)), p(Pt(ox + 0.35, 0.08)),
          Paint()
            ..color = Colors.black54
            ..strokeWidth = 3);
    }
  }

  double _scaleOf(Offset Function(Pt) p) =>
      (p(const Pt(1, 0)) - p(const Pt(0, 0))).distance;

  void _dashedArc(Canvas canvas, Rect rect, double start, double sweep, Paint paint) {
    const dash = 0.06, gap = 0.045;
    var a = start;
    final end = start + sweep;
    while (a < end) {
      canvas.drawArc(rect, a, math.min(dash, end - a), false, paint);
      a += dash + gap;
    }
  }

  void _text(Canvas canvas, String s, Offset at, double fontSize,
      {Color color = Colors.black54}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s, style: TextStyle(fontSize: fontSize, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(CranePainter old) => true;
}
