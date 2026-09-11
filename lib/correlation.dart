import 'models.dart';

class TriggerInsight {
  const TriggerInsight({
    required this.trigger,
    required this.exposedDays,
    required this.unexposedDays,
    required this.attacksWith,
    required this.attacksWithout,
    required this.riskWith,
    required this.riskWithout,
    required this.riskDelta,
    required this.reliable,
  });

  final String trigger;
  final int exposedDays;
  final int unexposedDays;
  final int attacksWith;
  final int attacksWithout;
  final double riskWith;
  final double riskWithout;
  final double riskDelta;
  final bool reliable;

  double get lift => riskWithout == 0 ? (riskWith > 0 ? 99.0 : 0.0) : riskWith / riskWithout;
}

List<TriggerInsight> analyzeTriggers(List<MigraineEntry> entries, {int minExposed = 2, int minUnexposed = 2}) {
  final valid = entries.where((e) => e.hasValidDate).toList();
  final results = <TriggerInsight>[];
  for (final trigger in triggerCatalog) {
    var exposed = 0;
    var unexposed = 0;
    var attacksWith = 0;
    var attacksWithout = 0;
    for (final entry in valid) {
      if (entry.triggers.contains(trigger)) {
        exposed++;
        if (entry.isAttack) attacksWith++;
      } else {
        unexposed++;
        if (entry.isAttack) attacksWithout++;
      }
    }
    final riskWith = exposed == 0 ? 0.0 : attacksWith / exposed;
    final riskWithout = unexposed == 0 ? 0.0 : attacksWithout / unexposed;
    results.add(TriggerInsight(
      trigger: trigger,
      exposedDays: exposed,
      unexposedDays: unexposed,
      attacksWith: attacksWith,
      attacksWithout: attacksWithout,
      riskWith: riskWith,
      riskWithout: riskWithout,
      riskDelta: riskWith - riskWithout,
      reliable: exposed >= minExposed && unexposed >= minUnexposed,
    ));
  }
  results.sort((a, b) {
    if (a.reliable != b.reliable) return a.reliable ? -1 : 1;
    final byDelta = b.riskDelta.compareTo(a.riskDelta);
    if (byDelta != 0) return byDelta;
    final byExposed = b.exposedDays.compareTo(a.exposedDays);
    if (byExposed != 0) return byExposed;
    return a.trigger.compareTo(b.trigger);
  });
  return results;
}

List<TriggerInsight> reliableInsights(List<MigraineEntry> entries) => analyzeTriggers(entries).where((i) => i.reliable).toList();

TriggerInsight? topTrigger(List<MigraineEntry> entries) {
  for (final insight in analyzeTriggers(entries)) {
    if (insight.reliable && insight.riskDelta > 0) return insight;
  }
  return null;
}

double averageSeverity(List<MigraineEntry> entries) {
  final valid = entries.where((e) => e.hasValidDate).toList();
  if (valid.isEmpty) return 0;
  return valid.fold<int>(0, (sum, e) => sum + e.severity) / valid.length;
}