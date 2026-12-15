import 'dart:math';

int dayOf(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

DateTime dateOf(int day) {
  final u = DateTime.fromMillisecondsSinceEpoch(
      day * Duration.millisecondsPerDay,
      isUtc: true);
  return DateTime(u.year, u.month, u.day);
}

class Stats {
  const Stats({
    required this.total,
    required this.today,
    required this.week,
    required this.average,
    required this.firstDay,
    this.progress,
    this.finishDay,
    this.neededPerDay,
  });

  final double total, today, week, average;
  final int firstDay;
  final double? progress; // 0..1, null если у цели нет финиша
  final int? finishDay; // прогноз
  final double? neededPerDay; // норма в день, чтобы успеть к сроку

  factory Stats.compute({
    required Map<int, double> byDay,
    required int startDay,
    required int today,
    double? target,
    double initial = 0,
    int? deadline,
  }) {
    var logged = 0.0, week = 0.0;
    var first = startDay;
    byDay.forEach((day, v) {
      if (day > today) return;
      logged += v;
      if (day > today - 7) week += v;
      first = min(first, day);
    });
    // Среднее по всем дням с начала, включая пустые.
    // Начальное значение в среднее не входит: оно сделано не за эти дни.
    final average = logged / max(1, today - first + 1);
    final total = initial + logged;
    double? needed;
    if (target != null && total < target && deadline != null && deadline >= today) {
      // От остатка на начало дня, чтобы норма не уменьшалась по мере записей сегодня.
      needed = (target - (total - (byDay[today] ?? 0))) / (deadline - today + 1);
    }
    int? finish;
    if (target != null && total < target && average > 0) {
      finish = today + ((target - total) / average - 1e-9).ceil();
    }
    return Stats(
      total: total,
      today: byDay[today] ?? 0,
      week: week,
      average: average,
      firstDay: first,
      progress: target == null || target <= 0 ? null : min(1, total / target),
      finishDay: finish,
      neededPerDay: needed,
    );
  }
}
