import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_correlator/models.dart';
import 'package:migraine_correlator/store.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('migraine_lens_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('missing diary file returns ten seeded days without writing', () async {
    final store = DiaryStore(path: tempDir.path + Platform.pathSeparator + 'diary.json');
    final loaded = await store.load();
    expect(loaded.length, 10);
    expect(loaded.first.date, '2026-12-01');
    expect(await File(store.path).exists(), isFalse);
  });

  test('save and load round-trip sorted valid entries', () async {
    final store = DiaryStore(path: tempDir.path + Platform.pathSeparator + 'nested' + Platform.pathSeparator + 'diary.json');
    final entries = [
      MigraineEntry(date: '2026-12-05', severity: 3, sleepHours: 7.25, triggers: {'stress', 'unknown-trigger'}, notes: 'late note'),
      MigraineEntry(date: '2026-12-01', severity: 6, sleepHours: 5.5, triggers: {'poor-sleep'}),
      MigraineEntry(date: '2026-02-30', severity: 9, sleepHours: 1, triggers: {'stress'}),
    ];
    await store.save(entries);
    final loaded = await store.load();
    expect(loaded.map((e) => e.date), ['2026-12-01', '2026-12-05']);
    expect(loaded.last.triggers, {'stress'});
    expect(loaded.last.sleepHours, 7.25);
    expect(loaded.last.notes, 'late note');
  });

  test('corrupt or non-list files return an empty diary safely', () async {
    final store = DiaryStore(path: tempDir.path + Platform.pathSeparator + 'broken.json');
    await File(store.path).writeAsString('{not json');
    expect(await store.load(), isEmpty);
    await File(store.path).writeAsString('{"date":"2026-12-01"}');
    expect(await store.load(), isEmpty);
    await File(store.path).writeAsString('');
    expect(await store.load(), isEmpty);
  });

  test('model parser clamps fields and filters unknown triggers and notes', () {
    final longNotes = 'n' * 260;
    final entry = MigraineEntry.fromJson({
      'date': '2026-02-30',
      'severity': 42,
      'sleepHours': -3,
      'triggers': ['poor-sleep', 'not-real', 7],
      'notes': longNotes,
    });
    expect(entry.hasValidDate, isFalse);
    expect(entry.severity, 10);
    expect(entry.sleepHours, 0.0);
    expect(entry.triggers, {'poor-sleep'});
    expect(entry.notes.length, 200);
    final good = MigraineEntry.fromJson({'date': '2024-02-29', 'severity': 5, 'sleepHours': 6.5, 'triggers': ['stress']});
    expect(good.hasValidDate, isTrue);
    expect(good.isAttack, isTrue);
  });

  test('loading filters malformed rows from existing files', () async {
    final store = DiaryStore(path: tempDir.path + Platform.pathSeparator + 'mixed.json');
    await File(store.path).writeAsString('[{"date":"2026-12-02","severity":7,"sleepHours":4,"triggers":["poor-sleep"]},{"date":"bad","severity":9},{"date":"2026-12-01","severity":"oops","triggers":"stress"}]');
    final loaded = await store.load();
    expect(loaded.length, 2);
    expect(loaded.first.date, '2026-12-01');
    expect(loaded.first.severity, 0);
    expect(loaded.last.date, '2026-12-02');
  });
}