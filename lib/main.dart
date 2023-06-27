import 'package:flutter/material.dart';
import 'correlation.dart';
import 'models.dart';
import 'store.dart';

void main() => runApp(const MigraineLensApp());

class MigraineLensApp extends StatelessWidget {
  const MigraineLensApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Migraine Lens',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF37474F)), useMaterial3: true),
        home: const DiaryPage(),
      );
}

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  final DiaryStore _store = DiaryStore();
  final List<MigraineEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await _store.load();
    if (!mounted) return;
    setState(() {
      _entries
        ..clear()
        ..addAll(loaded);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final attacks = _entries.where((e) => e.isAttack).length;
    final insights = analyzeTriggers(_entries);
    return Scaffold(
      appBar: AppBar(title: const Text('Migraine Lens')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
              Text('Days: ' + _entries.length.toString() + '  |  Attacks: ' + attacks.toString() + '  |  Top: ' + insights.first.trigger),
              const SizedBox(height: 12),
              ..._entries.map((e) => ListTile(contentPadding: EdgeInsets.zero, title: Text(e.date + ' - severity ' + e.severity.toString() + '/10'), subtitle: Text(e.triggers.join(', ')))),
            ]),
    );
  }
}