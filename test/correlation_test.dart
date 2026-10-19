import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_correlator/correlation.dart';
import 'package:migraine_correlator/models.dart';
import 'package:migraine_correlator/store.dart';

void main() {
  group('trigger correlation', () {
    test('seeded diary identifies poor-sleep as strongest reliable trigger', () {
      final entries = seedEntries();
      final insights = analyzeTriggers(entries);
      final poorSleep = insights.firstWhere((i) => i.trigger == 'poor-sleep');
      expect(poorSleep.exposedDays, 4);
      expect(poorSleep.attacksWith, 4);
      expect(poorSleep.riskWith, 1.0);
      expect(poorSleep.riskWithout, 0.0);
      expect(poorSleep.riskDelta, 1.0);
      expect(poorSleep.reliable, isTrue);
      expect(poorSleep.lift, 99.0);
      expect(insights.first.trigger, 'poor-sleep');
      final top = topTrigger(entries);
      expect(top?.trigger, 'poor-sleep');
      expect(averageSeverity(entries), 3.5);
    });

    test('reliable insights sort ahead of strong small-sample signals', () {
      final entries = seedEntries();
      final insights = analyzeTriggers(entries);
      final lastReliable = insights.lastIndexWhere((i) => i.reliable);
      final firstUnreliable = insights.indexWhere((i) => !i.reliable);
      expect(lastReliable, lessThan(firstUnreliable));
      final skippedMeal = insights.firstWhere((i) => i.trigger == 'skipped-meal');
      expect(skippedMeal.exposedDays, 1);
      expect(skippedMeal.reliable, isFalse);
      expect(skippedMeal.riskDelta, greaterThan(0.5));
      expect(reliableInsights(entries).map((i) => i.trigger), isNot(contains('skipped-meal')));
      expect(reliableInsights(entries).map((i) => i.trigger), contains('stress'));
    });

    test('small samples never produce a top trigger', () {
      final few = [
        MigraineEntry(date: '2026-12-01', severity: 8, sleepHours: 4, triggers: {'poor-sleep'}),
        MigraineEntry(date: '2026-12-02', severity: 1, sleepHours: 8, triggers: {}),
        MigraineEntry(date: '2026-12-03', severity: 7, sleepHours: 4, triggers: {'poor-sleep'}),
      ];
      final insights = analyzeTriggers(few);
      expect(insights.every((i) => !i.reliable), isTrue);
      expect(topTrigger(few), isNull);
      expect(reliableInsights(few), isEmpty);
    });

    test('empty input and invalid dates are ignored safely', () {
      expect(analyzeTriggers(const []).length, triggerCatalog.length);
      expect(averageSeverity(const []), 0);
      expect(topTrigger(const []), isNull);
      final entries = [
        MigraineEntry(date: '', severity: 10, sleepHours: 2, triggers: {'poor-sleep'}),
        MigraineEntry(date: '2026-02-30', severity: 9, sleepHours: 2, triggers: {'poor-sleep'}),
        ...seedEntries(),
      ];
      final poorSleep = analyzeTriggers(entries).firstWhere((i) => i.trigger == 'poor-sleep');
      expect(poorSleep.exposedDays, 4);
      expect(averageSeverity(entries), 3.5);
    });

    test('minimum exposed and unexposed thresholds change reliability', () {
      final entries = seedEntries();
      final strict = analyzeTriggers(entries, minExposed: 5, minUnexposed: 5);
      expect(strict.where((i) => i.reliable).map((i) => i.trigger), isNot(contains('poor-sleep')));
      final loose = analyzeTriggers(entries, minExposed: 1, minUnexposed: 1);
      final skippedMeal = loose.firstWhere((i) => i.trigger == 'skipped-meal');
      expect(skippedMeal.reliable, isTrue);
    });
  });
}