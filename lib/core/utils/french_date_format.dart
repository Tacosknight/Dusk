/// Formatage français concis (chiffres tabulaires) conforme au design system Dusk.
abstract final class FrenchDateFormat {
  static const List<String> _weekdaysShort = <String>[
    'Lun.',
    'Mar.',
    'Mer.',
    'Jeu.',
    'Ven.',
    'Sam.',
    'Dim.',
  ];

  static const List<String> _monthsShort = <String>[
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];

  static const List<String> _monthsFull = <String>[
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];

  /// Ex: `Dim. 20 déc.`
  static String headerDate(DateTime dt) {
    final String weekday = _weekdaysShort[dt.weekday - 1];
    final String month = _monthsShort[dt.month - 1];
    return '$weekday ${dt.day} $month';
  }

  /// Ex: `19 déc.`
  static String dayMonth(DateTime dt) {
    return '${dt.day} ${_monthsShort[dt.month - 1]}';
  }

  /// Ex: `20 nov. – 20 déc. 2026`
  static String periodRange(DateTime start, DateTime end) {
    return '${dayMonth(start)} – ${dayMonth(end)} ${end.year}';
  }

  /// Ex: `Décembre 2026`
  static String monthYear(int year, int month) {
    return '${_monthsFull[month - 1]} $year';
  }

  /// Ex: `08:00`
  static String timeHm(DateTime dt) {
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Ex: `3h` ou `2h30` ou `45 min`
  static String durationLabel(Duration? duration) {
    if (duration == null) {
      return 'En cours';
    }
    final int hours = duration.inHours;
    final int mins = duration.inMinutes.remainder(60);
    if (hours == 0) {
      return '$mins min';
    }
    if (mins == 0) {
      return '${hours}h';
    }
    return '${hours}h${mins.toString().padLeft(2, '0')}';
  }

  /// Ex: `5` ou `4,5`
  static String stockNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString().replaceAll('.', ',');
  }

  static String severityWord(int severity) {
    if (severity <= 3) {
      return 'Légère';
    }
    if (severity <= 6) {
      return 'Modérée';
    }
    if (severity <= 8) {
      return 'Sévère';
    }
    return 'Intense';
  }
}
