/// Formatage concis FR / EN (chiffres tabulaires) conforme au design system Dusk.
abstract final class FrenchDateFormat {
  static const List<String> _weekdaysShortFr = <String>[
    'Lun.',
    'Mar.',
    'Mer.',
    'Jeu.',
    'Ven.',
    'Sam.',
    'Dim.',
  ];

  static const List<String> _weekdaysShortEn = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthsShortFr = <String>[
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

  static const List<String> _monthsShortEn = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _monthsFullFr = <String>[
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

  static const List<String> _monthsFullEn = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// Ex: `Dim. 20 déc.` / `Sun, Dec 20`
  static String headerDate(DateTime dt, {bool isEnglish = false}) {
    if (isEnglish) {
      final String weekday = _weekdaysShortEn[dt.weekday - 1];
      final String month = _monthsShortEn[dt.month - 1];
      return '$weekday, $month ${dt.day}';
    }
    final String weekday = _weekdaysShortFr[dt.weekday - 1];
    final String month = _monthsShortFr[dt.month - 1];
    return '$weekday ${dt.day} $month';
  }

  /// Ex: `19 déc.` / `Dec 19`
  static String dayMonth(DateTime dt, {bool isEnglish = false}) {
    if (isEnglish) {
      return '${_monthsShortEn[dt.month - 1]} ${dt.day}';
    }
    return '${dt.day} ${_monthsShortFr[dt.month - 1]}';
  }

  /// Ex: `20 nov. – 20 déc. 2026` / `Nov 20 – Dec 20, 2026`
  static String periodRange(
    DateTime start,
    DateTime end, {
    bool isEnglish = false,
  }) {
    if (isEnglish) {
      return '${dayMonth(start, isEnglish: true)} – ${dayMonth(end, isEnglish: true)}, ${end.year}';
    }
    return '${dayMonth(start)} – ${dayMonth(end)} ${end.year}';
  }

  /// Ex: `Décembre 2026` / `December 2026`
  static String monthYear(int year, int month, {bool isEnglish = false}) {
    final List<String> months = isEnglish ? _monthsFullEn : _monthsFullFr;
    return '${months[month - 1]} $year';
  }

  /// Ex: `08:00`
  static String timeHm(DateTime dt) {
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Ex: `3h` ou `2h30` ou `45 min`
  static String durationLabel(Duration? duration, {bool isEnglish = false}) {
    if (duration == null) {
      return isEnglish ? 'Ongoing' : 'En cours';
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

  /// Ex: `5` ou `4,5` (FR) / `4.5` (EN)
  static String stockNumber(double value, {bool isEnglish = false}) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return isEnglish
        ? value.toString()
        : value.toString().replaceAll('.', ',');
  }

  static String severityWord(int severity, {bool isEnglish = false}) {
    if (severity <= 3) {
      return isEnglish ? 'Mild' : 'Légère';
    }
    if (severity <= 6) {
      return isEnglish ? 'Moderate' : 'Modérée';
    }
    if (severity <= 8) {
      return isEnglish ? 'Severe' : 'Sévère';
    }
    return 'Intense';
  }
}
