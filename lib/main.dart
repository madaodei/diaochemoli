import 'package:flutter/material.dart';
import 'ui/home_page.dart';

void main() => runApp(const CraneApp());

class CraneApp extends StatelessWidget {
  const CraneApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '吊装 2D 推演',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.orange),
      home: const HomePage(),
    );
  }
}
