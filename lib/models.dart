import 'dart:convert';

const List<String> triggerCatalog = ['poor-sleep', 'stress', 'skipped-meal', 'late-caffeine', 'screen-before-bed', 'weather-shift', 'dehydration', 'alcohol'];

class MigraineEntry {
  MigraineEntry({required this.date, required this.severity, required this.sleepHours, required this.triggers, this.notes = ''});

  final String date;
  final int severity;
  final double sleepHours;
  final Set<String> triggers;
  final String notes;

  static const int attackThreshold = 5;
  static const int maxNotesLength = 200;
  static final RegExp _dayPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  bool get isAttack => severity >= attackThreshold;
  bool get hasValidDate => validDate(date);

  static bool validDate(String value) {
    if (!_dayPattern.hasMatch(value)) return false;
    final parsed = DateTime.tryParse(value + 'T00:00:00Z');
    return parsed != null && parsed.toIso8601String().substring(0, 10) == value;
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'severity': severity.clamp(0, 10),
        'sleepHours': double.parse(sleepHours.clamp(0.0, 16.0).toStringAsFixed(2)),
        'triggers': triggers.where(triggerCatalog.contains).toSet().toList()..sort(),
        'notes': notes.length > maxNotesLength ? notes.substring(0, maxNotesLength) : notes,
      };

  factory MigraineEntry.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'] is String ? (json['date'] as String).trim() : '';
    final rawSeverity = json['severity'];
    final rawSleep = json['sleepHours'];
    final rawNotes = json['notes'] is String ? (json['notes'] as String).trim() : '';
    final triggers = <String>{};
    final rawTriggers = json['triggers'];
    if (rawTriggers is List) {
      for (final item in rawTriggers) {
        if (item is String && triggerCatalog.contains(item)) triggers.add(item);
      }
    }
    final severity = rawSeverity is num ? rawSeverity.round().clamp(0, 10).toInt() : 0;
    final sleep = rawSleep is num ? rawSleep.toDouble().clamp(0.0, 16.0).toDouble() : 7.0;
    return MigraineEntry(
      date: validDate(rawDate) ? rawDate : '',
      severity: severity,
      sleepHours: sleep.isNaN ? 7.0 : sleep,
      triggers: triggers,
      notes: rawNotes.length > maxNotesLength ? rawNotes.substring(0, maxNotesLength) : rawNotes,
    );
  }

  static List<MigraineEntry> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map>().map((m) => MigraineEntry.fromJson(Map<String, dynamic>.from(m))).toList();
    } catch (_) {
      return [];
    }
  }

  static String encodeList(List<MigraineEntry> entries) => jsonEncode(entries.map((e) => e.toJson()).toList());
}