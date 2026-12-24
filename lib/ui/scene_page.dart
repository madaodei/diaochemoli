import 'package:flutter/material.dart';
import '../logic/evaluator.dart';
import '../models/crane.dart';
import '../models/scenario.dart';
import 'obstacle_editor_page.dart';
import 'painters.dart';

class ScenePage extends StatefulWidget {
  final CraneModel crane;
  final LiftScenario scenario;
  const ScenePage({super.key, required this.crane, required this.scenario});

  @override
  State<ScenePage> createState() => _ScenePageState();
}

class _ScenePageState extends State<ScenePage> {
  Future<void> _editSafetyDistance() async {
    final ctrl =
        TextEditingController(text: widget.scenario.safetyDistance.toString());
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('安全距离阈值'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '阈值 (m)',
                helperText: '平面净空小于该值即告警，建议 ≥ 1.0',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [1.0, 1.5, 2.0].map((preset) {
                return ActionChip(
                  label: Text('${preset.toStringAsFixed(1)} m'),
                  onPressed: () => ctrl.text = preset.toString(),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              final x = double.tryParse(ctrl.text);
              if (x == null || x <= 0) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('请输入大于 0 的数值')),
                );
                return;
              }
              Navigator.pop(ctx, x);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (v != null) {
      setState(() => widget.scenario.safetyDistance = v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scenario = widget.scenario;
    final result = evaluate(widget.crane, scenario);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.crane.displayName),
        actions: [
          IconButton(
            tooltip: '编辑障碍物',
            icon: const Icon(Icons.edit_location_alt),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ObstacleEditorPage(obstacles: scenario.obstacles),
                ),
              );
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: CustomPaint(
              painter: TopViewPainter(scenario),
              child: const SizedBox.expand(),
            ),
          ),
          Expanded(
            flex: 2,
            child: CustomPaint(
              painter: SideViewPainter(scenario),
              child: const SizedBox.expand(),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey.shade100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '吊载方位: ${scenario.sector == LiftSector.front ? "前方 120°" : "侧后方 240°"}',
                ),
                Text('额定起重量: ${result.rated?.toStringAsFixed(1) ?? "—"} t'),
                Text(
                    '负载率: ${result.loadRate == null ? "—" : "${(result.loadRate! * 100).toStringAsFixed(0)}%"}'),
                Text(
                    '平面最小净空: ${result.minPlanClearance?.toStringAsFixed(2) ?? "—"} m'),
                Text(
                    '高度最小净空: ${result.minHeightClearance?.toStringAsFixed(2) ?? "—"} m'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '安全距离阈值: ${scenario.safetyDistance.toStringAsFixed(1)} m',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _editSafetyDistance,
                      child: const Text('调整'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ...result.warnings.map(
                  (w) => Text('⚠ $w', style: const TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
