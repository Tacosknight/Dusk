import 'dart:convert';

import 'package:drift/drift.dart';

/// Convertit une liste de créneaux horaires (`["08:00", "20:00"]`) en JSON TEXT.
class ReminderTimesConverter extends TypeConverter<List<String>, String> {
  const ReminderTimesConverter();

  @override
  List<String> fromSql(String fromDb) {
    if (fromDb.isEmpty) {
      return const <String>[];
    }
    final Object? decoded = jsonDecode(fromDb);
    if (decoded is! List<Object?>) {
      return const <String>[];
    }
    return decoded
        .whereType<String>()
        .map((String slot) => slot.trim())
        .where((String slot) => slot.isNotEmpty)
        .toList(growable: false);
  }

  @override
  String toSql(List<String> value) {
    return jsonEncode(value);
  }
}
