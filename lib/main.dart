// 吊车模拟（单文件版）
// 界面与数据来自网页版「吊车模拟」：坐标网格推演 + 12 吨三一 STC120C4 厂家性能表。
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

// ---------- 12 吨性能表数据（三一 STC120C4，4 节臂，支腿全伸，配重 0.64 t） ----------
// 来源：三一厂家样本（2023 年 3 月版）。数值含吊钩吊具重量，半径为吊载后实际半径。
const List<double> kBoomCols = [8.7, 12.6, 16.4, 20.3, 24.2, 28.1]; // 主臂长度（m）
const List<double> kSideRearRadii = [
  3, 3.5, 4, 4.5, 5, 5.5, 6, 6.5, 7, 8, 9, 10, 11, 12, 14, 16, 18, 20, 22
];
const List<double> kFrontRadii = [
  3, 3.5, 4, 4.5, 5, 5.5, 6, 6.5, 7, 8, 9, 10, 11, 12, 14, 16
];

// 侧后方 240°（吨），行=半径，列=主臂 8.7/12.6/16.4/20.3/24.2/28.1 m，null=厂家表无额定值
const List<List<double?>> kSideRearTable = [
  [12.0, 7.6, 7.1, null, null, null], // 半径 3 m
  [11.0, 7.6, 7.1, 6.5, null, null], // 半径 3.5 m
  [10.0, 7.5, 7.1, 6.5, null, null], // 半径 4 m
  [9.0, 7.5, 6.8, 6.5, 5.0, null], // 半径 4.5 m
  [8.0, 7.0, 6.8, 6.5, 5.0, null], // 半径 5 m
  [7.2, 6.5, 6.4, 6.2, 5.0, null], // 半径 5.5 m
  [6.5, 6.0, 5.9, 5.7, 5.0, null], // 半径 6 m
  [5.0, 5.6, 5.5, 5.4, 5.0, null], // 半径 6.5 m
  [null, 5.2, 5.2, 5.1, 4.5, 4.0], // 半径 7 m
  [null, 4.5, 4.5, 4.4, 4.3, 3.7], // 半径 8 m
  [null, 4.0, 3.8, 3.8, 3.7, 3.3], // 半径 9 m
  [null, 3.2, 3.2, 3.2, 3.1, 3.0], // 半径 10 m
  [null, null, 2.7, 2.7, 2.6, 2.8], // 半径 11 m
  [null, null, 2.3, 2.3, 2.3, 2.6], // 半径 12 m
  [null, null, 1.7, 1.7, 1.7, 1.7], // 半径 14 m
  [null, null, null, 1.3, 1.3, 1.3], // 半径 16 m
  [null, null, null, 1.0, 1.0, 1.0], // 半径 18 m
  [null, null, null, null, 0.7, 0.8], // 半径 20 m
  [null, null, null, null, null, 0.6], // 半径 22 m
];

// 前方 120°（吨）
const List<List<double?>> kFrontTable = [
  [12.0, null, null, null, null, null], // 半径 3 m
  [10.0, 7.5, null, null, null, null], // 半径 3.5 m
  [9.0, 7.5, 6.8, null, null, null], // 半径 4 m
  [8.0, 7.5, 6.8, 5.7, null, null], // 半径 4.5 m
  [6.0, 6.3, 6.5, 5.7, null, null], // 半径 5 m
  [5.0, 5.1, 5.3, 5.4, 5.0, null], // 半径 5.5 m
  [4.0, 4.1, 4.2, 4.3, 4.4, null], // 半径 6 m
  [null, 3.5, 3.6, 3.7, 3.8, null], // 半径 6.5 m
  [null, 3.0, 3.1, 3.2, 3.3, 3.3], // 半径 7 m
  [null, 2.2, 2.3, 2.4, 2.5, 2.5], // 半径 8 m
  [null, 1.7, 1.8, 1.9, 1.9, 2.0], // 半径 9 m
  [null, null, 1.2, 1.45, 1.45, 1.6], // 半径 10 m
  [null, null, 1.1, 1.2, 1.2, 1.2], // 半径 11 m
  [null, null, 0.9, 1.0, 1.0, 1.0], // 半径 12 m
  [null, null, null, 0.6, 0.6, 0.6], // 半径 14 m
  [null, null, null, null, 0.35, 0.35], // 半径 16 m
];

/// 查 12 吨表：半径/臂长在表内双线性插值；
/// 超出厂家表范围或落入无额定值区返回 null（不能外推）。
double? lookup12t({required bool front, required double radius, required double boom}) {
  final radii = front ? kFrontRadii : kSideRearRadii;
  final table = front ? kFrontTable : kSideRearTable;
  if (radius < radii.first || radius > radii.last) return null;
  if (boom < kBoomCols.first || boom > kBoomCols.last) return null;
  int bracket(List<double> xs, double v) {
    for (int i = 0; i < xs.length - 1; i++) {
      if (v <= xs[i + 1]) return i;
    }
    return xs.length - 2;
  }

  final ri = bracket(radii, radius);
  final bi = bracket(kBoomCols, boom);
  final r0 = radii[ri], r1 = radii[ri + 1];
  final b0 = kBoomCols[bi], b1 = kBoomCols[bi + 1];
  final tr = r1 == r0 ? 0.0 : (radius - r0) / (r1 - r0);
  final tb = b1 == b0 ? 0.0 : (boom - b0) / (b1 - b0);
  final v00 = table[ri][bi], v01 = table[ri][bi + 1];
  final v10 = table[ri + 1][bi], v11 = table[ri + 1][bi + 1];
  // 恰好落在表内节点/边上时，只要求用到的格子有值
  double? lerp(double? a, double? b, double t) {
    if (t == 0) return a;
    if (t == 1) return b;
    if (a == null || b == null) return null;
    return a + (b - a) * t;
  }

  final top = lerp(v00, v01, tb);
  final bottom = lerp(v10, v11, tb);
  return lerp(top, bottom, tr);
}

// ---------- 几何 ----------
class Pt {
  const Pt(this.x, this.y);
  final double x;
  final double y;
  Pt operator +(Pt o) => Pt(x + o.x, y + o.y);
}

/// 点到线段的带符号垂直距离：障碍物顶角在吊臂下方为正（有间隙），
/// 顶角越过吊臂线（抗臂）为负。
double signedDistToSegment(Pt p, Pt a, Pt b) {
  final dx = b.x - a.x, dy = b.y - a.y;
  final len2 = dx * dx + dy * dy;
  var t = len2 == 0 ? 0.0 : ((p.x - a.x) * dx + (p.y - a.y) * dy) / len2;
  t = t.clamp(0.0, 1.0);
  final cx = a.x + dx * t, cy = a.y + dy * t;
  final dist = math.sqrt((p.x - cx) * (p.x - cx) + (p.y - cy) * (p.y - cy));
  final cross = dx * (p.y - a.y) - dy * (p.x - a.x);
  return cross >= 0 ? -dist : dist;
}

enum WorkMode { main, jib, tower } // 主臂 / 主臂+副臂 / 主臂+塔臂

const double kCanvasBottomMargin = 86; // 画布底部留给跨距尺寸线与车尾标注

class Obstacle {
  final String name;
  bool enabled;
  double height;
  double distance; // 近侧边缘距回转中心的水平距离（m）
  Obstacle(
      {required this.name,
      required this.enabled,
      required this.height,
      required this.distance});
  static const double width = 4; // 障碍物宽度固定 4 m
  double get centerX => distance + width / 2; // 障碍物中心坐标（m）
}

class CraneHomePage extends StatefulWidget {
  const CraneHomePage({super.key});

  @override
  State<CraneHomePage> createState() => _CraneHomePageState();
}

class _CraneHomePageState extends State<CraneHomePage> {
  int tonnage = 12;
  bool frontSector = false; // false=侧后方 240°，true=前方 120°（仅 12 吨）
  WorkMode mode = WorkMode.main;
  double boomLen = 24.2; // 主臂长度（m）
  double boomAngle = 65; // 主臂角度（°）
  double pivotDist = 0; // 绞轴距离（m，距回转中心）
  double pivotHeight = 2; // 绞轴高度（m）
  double loadWeight = 2; // 吊物重量（t）
  final Obstacle obstacleA = Obstacle(name: 'A', enabled: true, height: 10, distance: 8);
  final Obstacle obstacleB = Obstacle(name: 'B', enabled: false, height: 15, distance: 14);
  int gridSize = 50; // 网格尺寸 50/100/150/250
  bool autoZoom = true;
  // 图上标注开关
  bool showCoord = true, showTrack = true, showAngle = true;
  bool showDims = true, showSpacing = true;

  double get maxBoom => tonnage == 12 ? 28.1 : 80.0;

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
      [obstacleA, obstacleB].where((o) => o.enabled).toList();

  /// 吊臂到障碍物间距：取各障碍物顶角到吊臂线段带符号垂直距离的最小值。
  double? get clearance {
    double? best;
    for (final o in activeObstacles) {
      for (final corner in [Pt(o.distance, o.height), Pt(o.distance + Obstacle.width, o.height)]) {
        final d = signedDistToSegment(corner, pivot, boomTip);
        if (best == null || d < best) best = d;
      }
    }
    return best;
  }

  // 跨距分两段（见图上尺寸线与测量面板）：
  // 第一段 吊车（回转中心 0）→ 障碍物中心 o.centerX；
  // 第二段 障碍物中心 o.centerX → 吊物（吊钩垂线 hookPoint.x），未跨过中心为负。

  double? get rated {
    if (tonnage != 12) return null; // 其余吨位性能表待补，不编造数字
    return lookup12t(front: frontSector, radius: workRadius, boom: boomLen);
  }

  void _setBoom(double len, double angle) {
    setState(() {
      boomLen = len.clamp(8.7, maxBoom);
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
    if (tonnage != 12) {
      verdict = '性能表待补';
      verdictColor = Colors.blueGrey;
      advice = '$tonnage 吨档目前只做几何推演，额定起重量待补厂家表后再算。';
    } else if (r == null) {
      verdict = '不能这样吊';
      verdictColor = Colors.red;
      advice = '厂家表无此工况（半径 ${fmt(workRadius)} m / 臂长 ${fmt(boomLen)} m），不能外推。减小半径或换臂长再试。';
    } else if (clear != null && clear < 0) {
      verdict = '不能这样吊';
      verdictColor = Colors.red;
      advice = '吊臂会碰障碍物（抗臂），间距 ${fmt(clear)} m。抬高角度、加长主臂或把车挪远。';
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
      advice = '在额定范围内，仍须核对本车厂家表与力矩限制器。';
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
          const SizedBox(height: 12),
          // 吨位选择
          const Text('吨位', style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 6,
            children: [
              for (final t in [12, 25, 50, 80, 100, 130, 200, 300])
                ChoiceChip(
                  label: Text('$t 吨'),
                  selected: tonnage == t,
                  onSelected: (_) => setState(() {
                    tonnage = t;
                    if (boomLen > maxBoom) boomLen = maxBoom;
                  }),
                ),
            ],
          ),
          if (tonnage == 12) ...[
            const SizedBox(height: 8),
            const Text('吊载方位（三一 STC120C4）',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('侧后方 240°'),
                  selected: !frontSector,
                  onSelected: (_) => setState(() => frontSector = false),
                ),
                ChoiceChip(
                  label: const Text('前方 120°'),
                  selected: frontSector,
                  onSelected: (_) => setState(() => frontSector = true),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          // 结果区（紧跟吨位选择，靠前显示）
          Card(
            color: verdictColor.withOpacity(0.12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(verdict,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: verdictColor)),
                  const SizedBox(height: 6),
                  Text(tonnage != 12
                      ? '额定起重量：性能表待补'
                      : r == null
                          ? '额定起重量：厂家表无此工况，不能外推'
                          : '额定起重量：${fmt(r)} t'
                              '${loadRate != null ? '　负载率：${(loadRate * 100).toStringAsFixed(0)}%' : ''}'),
                  Text('工作半径：${fmt(workRadius)} m　起升高度：${fmt(liftHeight)} m'),
                  const SizedBox(height: 4),
                  Text(advice),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // 性能表区块常驻显示：12 吨显示完整表，其余吨位显示待补占位
          Text(
              tonnage == 12
                  ? '12 吨性能表（${frontSector ? '前方 120°' : '侧后方 240°'}，单位 t，— = 无额定值）'
                  : '$tonnage 吨性能表',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          if (tonnage == 12)
            _buildTable()
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black26),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade100,
              ),
              child: Text(
                  '$tonnage 吨性能表待补：这一档目前只做几何推演，额定起重量暂不计算。'
                  '切回 12 吨可查看三一 STC120C4 完整性能表。'),
            ),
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
          // 参数步进器
          _stepper('主臂臂长', boomLen, 'm', 0.5, (v) => _setBoom(v, boomAngle)),
          _stepper('主臂角度', boomAngle, '°', 1, (v) => _setBoom(boomLen, v)),
          _stepper('绞轴距离', pivotDist, 'm', 0.1,
              (v) => setState(() => pivotDist = v.clamp(-2, 3))),
          _stepper('绞轴高度', pivotHeight, 'm', 0.1,
              (v) => setState(() => pivotHeight = v.clamp(0.5, 5))),
          _stepper('吊物重量', loadWeight, 't', 0.5,
              (v) => setState(() => loadWeight = v.clamp(0.1, 300))),
          _obstacleControls('障碍物 A', obstacleA),
          _obstacleControls('障碍物 B', obstacleB),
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
            '安全提示：12 吨表为代表车型三一 STC120C4（支腿全伸、配重 0.64 t），'
            '数值含吊钩吊具重量。正式作业以本车铭牌/厂家性能表和力矩限制器为准；'
            '本推演未考虑吊臂挠度、风载与地面沉降。',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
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

  Widget _obstacleControls(String label, Obstacle o) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          value: o.enabled,
          onChanged: (v) => setState(() => o.enabled = v),
        ),
        if (o.enabled) ...[
          _stepper('$label 高度', o.height, 'm', 0.5,
              (v) => setState(() => o.height = v.clamp(0.5, 100))),
          _stepper('$label 距离', o.distance, 'm', 0.5,
              (v) => setState(() => o.distance = v.clamp(0, 200))),
        ],
      ],
    );
  }

  Widget _buildTable() {
    final radii = frontSector ? kFrontRadii : kSideRearRadii;
    final table = frontSector ? kFrontTable : kSideRearTable;
    // 当前工况最近的行/列
    int nearest(List<double> xs, double v) {
      var best = 0;
      for (int i = 1; i < xs.length; i++) {
        if ((xs[i] - v).abs() < (xs[best] - v).abs()) best = i;
      }
      return best;
    }

    final curRow = nearest(radii, workRadius);
    final curCol = nearest(kBoomCols, boomLen);
    Widget cell(String text, {bool header = false, bool current = false, bool bold = false}) {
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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            cell('半径\\臂长', header: true),
            for (final b in kBoomCols) cell(fmt(b), header: true),
          ]),
          for (int i = 0; i < radii.length; i++)
            Row(children: [
              cell(fmt(radii[i]), header: true),
              for (int j = 0; j < kBoomCols.length; j++)
                cell(
                  table[i][j] == null ? '—' : fmt(table[i][j]!),
                  current: i == curRow && j == curCol,
                  bold: table[i][j] != null && table[i][j]! >= loadWeight,
                ),
            ]),
        ],
      ),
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
    // 跨距两段：吊车（0）→ 障碍物中心 → 吊物（吊钩垂线坐标）
    final spanLines = activeObstacles.isEmpty
        ? '跨距 —'
        : activeObstacles
            .map((o) => '跨距${o.name} 吊车→中心 ${fmt(o.centerX)} m；'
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
              // 右上角测量结果
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 262),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.88),
                    border: Border.all(color: Colors.black26),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '测量结果\n'
                    '起升高度 ${fmt(liftHeight)} m\n'
                    '工作半径 ${fmt(workRadius)} m\n'
                    '吊臂到障碍物间距 ${clear == null ? '—' : '${fmt(clear)} m'}\n'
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
            '${o.name}中心 ${o.centerX.toStringAsFixed(1)}',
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
    // 间距标注
    if (showSpacing && clearance != null && obstacles.isNotEmpty) {
      final o = obstacles.first;
      final corner = Pt(o.distance, o.height);
      _text(
        canvas,
        '间距 ${clearance!.toStringAsFixed(2)}m',
        p(corner) + const Offset(-4, -28),
        11,
        color: clearance! < 0 ? Colors.red : Colors.green.shade800,
      );
    }
    // 跨距两段尺寸线（随「间距」开关）：吊车(0) → 障碍物中心 → 吊物(吊钩垂线)
    final groundY = p(const Pt(0, 0)).dy;
    if (showSpacing) {
      final rowColors = [Colors.purple.shade700, Colors.blue.shade800];
      for (int i = 0; i < obstacles.length; i++) {
        final o = obstacles[i];
        final color = rowColors[i % rowColors.length];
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
        String n(double v) => v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2);
        _text(canvas, '跨距${o.name}', Offset(4, rowY - 6), 10, color: color);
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
