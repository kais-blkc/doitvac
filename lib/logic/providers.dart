import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../services/reminders.dart';
import 'stats.dart';

final dbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final remindersProvider = Provider<Reminders>((_) => Reminders());

/// Обновляется при возврате в приложение, чтобы после полуночи был новый день.
class Today extends Notifier<int> {
  @override
  int build() => dayOf(DateTime.now());
  void refresh() => state = dayOf(DateTime.now());
}

final todayProvider = NotifierProvider<Today, int>(Today.new);

final goalsProvider =
    StreamProvider((ref) => ref.watch(dbProvider).watchGoals());

final entriesProvider =
    StreamProvider((ref) => ref.watch(dbProvider).watchEntries());

final daysProvider = Provider.family<Map<int, double>, int>((ref, goalId) => {
      for (final e in ref.watch(entriesProvider).value ?? <Entry>[])
        if (e.goalId == goalId) e.day: e.amount,
    });

final statsProvider = Provider.family<Stats?, int>((ref, goalId) {
  final goals = ref.watch(goalsProvider).value ?? [];
  final goal = goals.where((g) => g.id == goalId).firstOrNull;
  if (goal == null) return null;
  return Stats.compute(
    byDay: ref.watch(daysProvider(goalId)),
    startDay: goal.startDay,
    today: ref.watch(todayProvider),
    target: goal.target,
    initial: goal.initial,
    deadline: goal.deadline,
  );
});
