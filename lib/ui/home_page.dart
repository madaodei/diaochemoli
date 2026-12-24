import 'package:flutter/material.dart';
import '../data/crane_database.dart';
import '../models/crane.dart';
import '../models/scenario.dart';
import 'obstacle_editor_page.dart';
import 'scene_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  CraneModel _crane = kCraneDatabase.first;
  final _scenario = LiftScenario(
    obstacles: [
      const Obstacle(name: '烟囱', x: 6, y: 5, width: 3, depth: 3, height: 12),
    ],
  );
  int? _tonnageFilter;

  void _selectTonnage(int? t) {
    setState(() {
      _tonnageFilter = t;
      final list = t == null
          ? kCraneDatabase
          : kCraneDatabase.where((c) => c.tonnage == t).toList();
      if (!list.contains(_crane)) _crane = list.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tonnages =
        kCraneDatabase.map((c) => c.tonnage).toSet().toList()..sort();
    final filtered = _tonnageFilter == null
        ? kCraneDatabase
        : kCraneDatabase.where((c) => c.tonnage == _tonnageFilter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('吊装 2D 推演')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('全部'),
                selected: _tonnageFilter == null,
                onSelected: (_) => _selectTonnage(null),
              ),
              ...tonnages.map((t) => ChoiceChip(
                    label: Text('${t}t'),
                    selected: _tonnageFilter == t,
                    onSelected: (_) => _selectTonnage(t),
                  )),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<CraneModel>(
            value: _crane,
            decoration: const InputDecoration(labelText: '车型'),
            items: filtered
                .map((c) => DropdownMenuItem(value: c, child: Text(c.displayName)))
                .toList(),
            onChanged: (v) => setState(() => _crane = v!),
          ),
          const SizedBox(height: 12),
          _numField('吊物重量 (t)', _scenario.loadWeight,
              (v) => _scenario.loadWeight = v),
          _numField('作业幅度 (m)', _scenario.radius, (v) => _scenario.radius = v),
          _numField('臂长 (m)', _scenario.boomLength,
              (v) => _scenario.boomLength = v),
          _numField('仰角 (°)', _scenario.boomAngleDeg,
              (v) => _scenario.boomAngleDeg = v),
          _numField('吊钩高度 (m)', _scenario.hookHeight,
              (v) => _scenario.hookHeight = v),
          _numField('回转起始 (°)', _scenario.slewStartDeg,
              (v) => _scenario.slewStartDeg = v),
          _numField('回转终止 (°)', _scenario.slewEndDeg,
              (v) => _scenario.slewEndDeg = v),
          const SizedBox(height: 12),
          DropdownButtonFormField<OutriggerState>(
            value: _scenario.outrigger,
            decoration: const InputDecoration(labelText: '支腿状态'),
            items: const [
              DropdownMenuItem(value: OutriggerState.full, child: Text('全伸')),
              DropdownMenuItem(value: OutriggerState.half, child: Text('半伸')),
              DropdownMenuItem(
                  value: OutriggerState.retracted, child: Text('收腿（禁用）')),
            ],
            onChanged: (v) => setState(() => _scenario.outrigger = v!),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<LiftSector>(
            value: _scenario.sector,
            decoration: const InputDecoration(labelText: '吊载方位'),
            items: const [
              DropdownMenuItem(
                  value: LiftSector.sideRear, child: Text('侧后方 240°')),
              DropdownMenuItem(value: LiftSector.front, child: Text('前方 120°')),
            ],
            onChanged: (v) => setState(() => _scenario.sector = v!),
          ),
          const SizedBox(height: 12),
          _numField(
            '安全距离阈值 (m)',
            _scenario.safetyDistance,
            (v) {
              if (v > 0) _scenario.safetyDistance = v;
            },
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.warning_amber, color: Colors.red),
              title: Text('障碍物（${_scenario.obstacles.length}）'),
              subtitle: Text(
                _scenario.obstacles.isEmpty
                    ? '未设置，点击管理添加'
                    : _scenario.obstacles.map((o) => o.name).join('、'),
              ),
              trailing: TextButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ObstacleEditorPage(obstacles: _scenario.obstacles),
                    ),
                  );
                  setState(() {});
                },
                child: const Text('管理'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScenePage(crane: _crane, scenario: _scenario),
              ),
            ),
            child: const Text('开始推演'),
          ),
        ],
      ),
    );
  }

  Widget _numField(String label, double value, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        initialValue: value.toString(),
        decoration: InputDecoration(labelText: label),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (t) {
          final v = double.tryParse(t);
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}
