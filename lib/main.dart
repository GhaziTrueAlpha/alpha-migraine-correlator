import 'package:flutter/material.dart';
import 'charts.dart';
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

  Future<void> _persist() async {
    try {
      await _store.save(_entries);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save diary on this device.')));
    }
  }

  String _nextDate() {
    if (_entries.isEmpty) return DateTime.now().toIso8601String().substring(0, 10);
    final last = DateTime.tryParse(_entries.last.date);
    if (last == null) return DateTime.now().toIso8601String().substring(0, 10);
    return last.add(const Duration(days: 1)).toIso8601String().substring(0, 10);
  }

  Future<void> _openAdd() async {
    final entry = await showDialog<MigraineEntry>(context: context, builder: (ctx) => _AddEntryDialog(initialDate: _nextDate()));
    if (entry == null) return;
    setState(() {
      _entries.removeWhere((e) => e.date == entry.date);
      _entries.add(entry);
      _entries.sort((a, b) => a.date.compareTo(b.date));
    });
    await _persist();
  }

  Widget _statChip(String label, String value) => Chip(label: Text(label + ': ' + value));

  @override
  Widget build(BuildContext context) {
    final insights = analyzeTriggers(_entries);
    final top = topTrigger(_entries);
    final attacks = _entries.where((e) => e.isAttack).length;
    final average = averageSeverity(_entries);
    return Scaffold(
      appBar: AppBar(title: const Text('Migraine Lens')),
      floatingActionButton: FloatingActionButton.extended(onPressed: _openAdd, icon: const Icon(Icons.edit_calendar), label: const Text('Log day')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
              Wrap(spacing: 8, runSpacing: 8, children: [
                _statChip('Days', _entries.length.toString()),
                _statChip('Attack days', attacks.toString()),
                _statChip('Avg severity', average.toStringAsFixed(1)),
              ]),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(top == null ? 'No reliable trigger signal yet' : 'Strongest signal: ' + top.trigger, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(top == null
                        ? 'Keep logging days with and without each trigger. A trigger needs at least two exposed and two unexposed days before it is ranked as reliable.'
                        : 'Attack risk ' + (top.riskWith * 100).round().toString() + '% with trigger vs ' + (top.riskWithout * 100).round().toString() + '% without, across ' + top.exposedDays.toString() + ' exposed days.'),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Text('Trigger risk difference', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              TriggerBarChart(insights: insights),
              const SizedBox(height: 4),
              const Text('* fewer than two exposed or unexposed days; dimmed bars are not reliable.', style: TextStyle(fontSize: 11, color: Color(0xFF78909C))),
              const SizedBox(height: 12),
              Text('Diary', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              if (_entries.isEmpty)
                const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Text('No entries yet. Log today to start finding patterns.'))
              else
                ..._entries.reversed.map((e) => Dismissible(
                      key: ObjectKey(e),
                      direction: DismissDirection.endToStart,
                      background: Container(color: Colors.red.shade50, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete_outline)),
                      onDismissed: (_) {
                        setState(() => _entries.remove(e));
                        _persist();
                      },
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(e.date + '  -  severity ' + e.severity.toString() + '/10'),
                        subtitle: Text('Sleep ' + e.sleepHours.toStringAsFixed(1) + ' h' + (e.triggers.isEmpty ? ' - no triggers tagged' : ' - ' + e.triggers.join(', '))),
                        trailing: Icon(e.isAttack ? Icons.warning_amber_rounded : Icons.check_circle_outline, color: e.isAttack ? Colors.deepOrange : Colors.green),
                      ),
                    )),
            ]),
    );
  }
}

class _AddEntryDialog extends StatefulWidget {
  const _AddEntryDialog({required this.initialDate});

  final String initialDate;

  @override
  State<_AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<_AddEntryDialog> {
  late final TextEditingController _dateController;
  int _severity = 4;
  double _sleep = 7.0;
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(text: widget.initialDate);
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  void _submit() {
    final date = _dateController.text.trim();
    if (!MigraineEntry.validDate(date)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Use a real YYYY-MM-DD date.')));
      return;
    }
    Navigator.of(context).pop(MigraineEntry(date: date, severity: _severity, sleepHours: _sleep, triggers: Set<String>.from(_selected)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log a day'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(controller: _dateController, decoration: const InputDecoration(labelText: 'Date YYYY-MM-DD')),
          const SizedBox(height: 8),
          Text('Pain severity: ' + _severity.toString() + '/10'),
          Slider(value: _severity.toDouble(), min: 0, max: 10, divisions: 10, onChanged: (v) => setState(() => _severity = v.round())),
          Text('Sleep: ' + _sleep.toStringAsFixed(1) + ' h'),
          Slider(value: _sleep, min: 0, max: 12, divisions: 24, onChanged: (v) => setState(() => _sleep = v)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: triggerCatalog.map((t) => FilterChip(
              label: Text(t),
              selected: _selected.contains(t),
              onSelected: (on) {
                setState(() {
                  if (on) {
                    _selected.add(t);
                  } else {
                    _selected.remove(t);
                  }
                });
              },
            )).toList(),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Save day')),
      ],
    );
  }
}