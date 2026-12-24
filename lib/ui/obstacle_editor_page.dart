import 'package:flutter/material.dart';
import '../models/scenario.dart';

class ObstacleEditorPage extends StatefulWidget {
  final List<Obstacle> obstacles;
  const ObstacleEditorPage({super.key, required this.obstacles});

  @override
  State<ObstacleEditorPage> createState() => _ObstacleEditorPageState();
}

class _ObstacleEditorPageState extends State<ObstacleEditorPage> {
  Future<void> _edit({Obstacle? existing, int? index}) async {
    final result = await showDialog<Obstacle>(
      context: context,
      builder: (_) => _ObstacleDialog(existing: existing),
    );
    if (result == null) return;
    setState(() {
      if (index == null) {
        widget.obstacles.add(result);
      } else {
        widget.obstacles[index] = result;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.obstacles;
    return Scaffold(
      appBar: AppBar(title: const Text('障碍物管理')),
      body: list.isEmpty
          ? const Center(child: Text('暂无障碍物，点击右下角 + 添加'))
          : ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final o = list[i];
                return ListTile(
                  leading: const Icon(Icons.crop_square, color: Colors.red),
                  title: Text(o.name),
                  subtitle: Text(
                    '中心(${o.x.toStringAsFixed(1)}, ${o.y.toStringAsFixed(1)}) '
                    '尺寸 ${o.width.toStringAsFixed(1)}×${o.depth.toStringAsFixed(1)} '
                    '高 ${o.height.toStringAsFixed(1)}m'
                    '${o.clearanceOverride != null ? " · 安全距离 ${o.clearanceOverride!.toStringAsFixed(1)}m" : ""}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _edit(existing: o, index: i),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() => list.removeAt(i)),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ObstacleDialog extends StatefulWidget {
  final Obstacle? existing;
  const _ObstacleDialog({this.existing});

  @override
  State<_ObstacleDialog> createState() => _ObstacleDialogState();
}

class _ObstacleDialogState extends State<_ObstacleDialog> {
  late final TextEditingController _name;
  late final TextEditingController _x, _y, _w, _d, _h, _clearance;

  @override
  void initState() {
    super.initState();
    final o = widget.existing;
    _name = TextEditingController(text: o?.name ?? '');
    _x = TextEditingController(text: (o?.x ?? 0).toString());
    _y = TextEditingController(text: (o?.y ?? 0).toString());
    _w = TextEditingController(text: (o?.width ?? 2).toString());
    _d = TextEditingController(text: (o?.depth ?? 2).toString());
    _h = TextEditingController(text: (o?.height ?? 5).toString());
    _clearance =
        TextEditingController(text: o?.clearanceOverride?.toString() ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _x.dispose();
    _y.dispose();
    _w.dispose();
    _d.dispose();
    _h.dispose();
    _clearance.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final x = double.tryParse(_x.text) ?? 0;
    final y = double.tryParse(_y.text) ?? 0;
    final w = double.tryParse(_w.text) ?? 2;
    final d = double.tryParse(_d.text) ?? 2;
    final h = double.tryParse(_h.text) ?? 5;
    if (w <= 0 || d <= 0 || h <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('尺寸和高度必须大于 0')),
      );
      return;
    }
    final clearanceText = _clearance.text.trim();
    double? clearanceOverride;
    if (clearanceText.isNotEmpty) {
      clearanceOverride = double.tryParse(clearanceText);
      if (clearanceOverride == null || clearanceOverride <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('单独安全距离必须为空或大于 0')),
        );
        return;
      }
    }
    Navigator.pop(
      context,
      Obstacle(
        name: name.isEmpty ? '障碍物' : name,
        x: x,
        y: y,
        width: w,
        depth: d,
        height: h,
        clearanceOverride: clearanceOverride,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? '添加障碍物' : '编辑障碍物'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: '名称（如烟囱、管架）'),
            ),
            _numField('中心 X (m)', _x),
            _numField('中心 Y (m)', _y),
            _numField('宽度 X 向 (m)', _w),
            _numField('深度 Y 向 (m)', _d),
            _numField('高度 (m)', _h),
            TextField(
              controller: _clearance,
              decoration: const InputDecoration(
                labelText: '单独安全距离 (m)',
                helperText: '留空则用全局阈值',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('取消')),
        ElevatedButton(onPressed: _save, child: const Text('保存')),
      ],
    );
  }

  Widget _numField(String label, TextEditingController c) {
    return TextField(
      controller: c,
      decoration: InputDecoration(labelText: label),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    );
  }
}
