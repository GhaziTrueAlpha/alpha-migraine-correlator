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

List<TriggerInsight> analyzeTriggers(List<MigraineEntry> entries) {
  final valid = entries.where((e) => e.hasValidDate).toList();
  final results = <TriggerInsight>[];
  for (final trigger in triggerCatalog) {
    var exposed = 0;
    var unexposed = 0;
    var attacksWith = 0;
    var attacksWithout = 0;
    for (final entry in valid) {
      final hit = entry.triggers.contains(trigger);
      if (hit) {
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
      reliable: exposed > 0 && unexposed > 0,
    ));
  }
  results.sort((a, b) => b.riskDelta.compareTo(a.riskDelta));
  return results;
}