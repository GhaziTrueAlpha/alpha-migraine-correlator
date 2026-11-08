import 'dart:convert';
import 'dart:io';
import 'models.dart';

class DiaryStore {
  DiaryStore({String? path}) : path = path ?? (Directory.systemTemp.path + Platform.pathSeparator + 'migraine_lens_diary.json');

  final String path;

  Future<List<MigraineEntry>> load() async {
    try {
      final file = File(path);
      if (!await file.exists()) return seedEntries();
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final entries = decoded
          .whereType<Map>()
          .map((m) => MigraineEntry.fromJson(Map<String, dynamic>.from(m)))
          .where((e) => e.hasValidDate)
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      return entries;
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<MigraineEntry> entries) async {
    final clean = entries.where((e) => e.hasValidDate).map((e) => MigraineEntry.fromJson(e.toJson())).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final file = File(path);
    if (!await file.parent.exists()) await file.parent.create(recursive: true);
    await file.writeAsString(MigraineEntry.encodeList(clean), flush: true);
  }
}

List<MigraineEntry> seedEntries() => [
      MigraineEntry(date: '2026-12-01', severity: 1, sleepHours: 7.5, triggers: {'stress'}),
      MigraineEntry(date: '2026-12-02', severity: 7, sleepHours: 4.5, triggers: {'poor-sleep', 'stress'}),
      MigraineEntry(date: '2026-12-03', severity: 2, sleepHours: 7.0, triggers: {'screen-before-bed'}),
      MigraineEntry(date: '2026-12-04', severity: 8, sleepHours: 5.0, triggers: {'poor-sleep', 'skipped-meal', 'dehydration'}),
      MigraineEntry(date: '2026-12-05', severity: 1, sleepHours: 8.0, triggers: {}),
      MigraineEntry(date: '2026-12-06', severity: 6, sleepHours: 4.0, triggers: {'poor-sleep', 'screen-before-bed'}),
      MigraineEntry(date: '2026-12-07', severity: 0, sleepHours: 8.0, triggers: {}),
      MigraineEntry(date: '2026-12-08', severity: 7, sleepHours: 4.0, triggers: {'poor-sleep', 'stress', 'late-caffeine'}),
      MigraineEntry(date: '2026-12-09', severity: 2, sleepHours: 7.5, triggers: {'screen-before-bed'}),
      MigraineEntry(date: '2026-12-10', severity: 1, sleepHours: 7.0, triggers: {'stress'}),
    ];