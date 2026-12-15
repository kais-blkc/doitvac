import '../data/database.dart';

String fmt(double v) {
  final r = (v * 10).round() / 10;
  return r == r.roundToDouble()
      ? r.toInt().toString()
      : r.toStringAsFixed(1).replaceAll('.', ',');
}

/// Норму округляем вверх, иначе по ней можно не успеть.
String fmtNeeded(double v, String unit) {
  final k = unit == 'km' || unit == 'hours' ? 10 : 1;
  return fmt((v * k - 1e-9).ceil() / k);
}

double? parseAmount(String s) {
  final v = double.tryParse(s.trim().replaceAll(',', '.'));
  return v != null && v.isFinite && v >= 0 ? v : null;
}

extension GoalUnits on Goal {
  String get short => switch (unit) {
        'pages' => 'стр',
        'km' => 'км',
        'hours' => 'ч',
        _ => customUnit,
      };

  /// Родительный падеж после «из N».
  String genitive(double n) {
    final one = n == n.roundToDouble() && n % 10 == 1 && n % 100 != 11;
    return switch (unit) {
      'pages' => one ? 'страницы' : 'страниц',
      'km' => 'км',
      'hours' => one ? 'часа' : 'часов',
      _ => customUnit,
    };
  }

  String get logLabel => switch (unit) {
        'pages' => 'Записать страницы',
        'km' => 'Записать километры',
        'hours' => 'Записать часы',
        _ => 'Записать прогресс',
      };

  List<double> get quick => switch (unit) {
        'pages' => [5, 10, 20],
        'km' => [1, 3, 5],
        'hours' => [0.5, 1, 2],
        _ => [1, 5, 10],
      };
}
