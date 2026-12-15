import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic/providers.dart';
import '../logic/stats.dart';
import '../logic/units.dart';
import '../theme.dart';
import 'goal_form_screen.dart';
import 'widgets/day_grid.dart';
import 'widgets/entry_sheet.dart';
import 'widgets/pressable.dart';

class GoalScreen extends ConsumerWidget {
  const GoalScreen({super.key, required this.goalId});
  final int goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = (ref.watch(goalsProvider).value ?? [])
        .where((g) => g.id == goalId)
        .firstOrNull;
    final stats = ref.watch(statsProvider(goalId));
    if (goal == null || stats == null) return const Scaffold();

    final p = context.p;
    final color = p.accent(goal.color);
    final today = ref.watch(todayProvider);
    final days = ref.watch(daysProvider(goalId));
    final t = goal.target;

    String shortDate(int day) {
      final date = dateOf(day);
      return DateFormat(
        date.year == dateOf(today).year ? 'd MMMM' : 'd MMMM y',
        'ru',
      ).format(date);
    }

    String withUnit(double v) => '${fmt(v)} ${goal.short}';
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(label, style: ts(15, color: p.muted)),
          ),
          Text(value, style: ts(18, w: 500)),
        ],
      ),
    );

    var finish = '—';
    if (t != null && stats.total >= t) {
      finish = 'Готово';
    } else if (stats.finishDay != null) {
      final date = dateOf(stats.finishDay!);
      finish = DateFormat(
        date.year == dateOf(today).year ? 'd MMMM' : 'd MMMM y',
        'ru',
      ).format(date);
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Pressable(
                    scale: .82,
                    child: IconButton(
                      tooltip: 'Назад',
                      icon: const Icon(Icons.chevron_left, size: 32),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Spacer(),
                  Pressable(
                    scale: .82,
                    child: IconButton(
                      tooltip: 'Настройки цели',
                      icon: const Icon(Icons.tune),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GoalFormScreen(goal: goal),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 12),
                  children: [
                    Text(goal.name, style: ts(26, w: 600)),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 80,
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: stats.total),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => Text(
                            fmt(v == stats.total ? v : v.roundToDouble()),
                            style: ts(
                              80,
                              w: 500,
                              color: color,
                              spacing: -2,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t == null
                          ? goal.genitive(stats.total)
                          : 'из ${fmt(t)} ${goal.genitive(t)}',
                      style: ts(16, color: p.muted),
                    ),
                    const SizedBox(height: 18),
                    row('Сегодня', withUnit(stats.today)),
                    row('За неделю', withUnit(stats.week)),
                    row('В среднем за день', withUnit(stats.average)),
                    if (t != null) row('Закончишь', finish),
                    if (stats.neededPerDay != null)
                      row(
                        'Нужно в день до ${shortDate(goal.deadline!)}',
                        '${fmtNeeded(stats.neededPerDay!, goal.unit)} ${goal.short}',
                      )
                    else if (t != null &&
                        stats.total < t &&
                        goal.deadline != null &&
                        goal.deadline! < today)
                      row('Срок был ${shortDate(goal.deadline!)}', 'Прошёл'),
                    const SizedBox(height: 36),
                    DayGrid(
                      days: days,
                      today: today,
                      firstDay: stats.firstDay,
                      color: color,
                      onTap: (day) =>
                          showEntrySheet(context, goal, day, edit: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: Pressable(
                  scale: .97,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: onColor(color),
                      textStyle: ts(17, w: 500),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () => showEntrySheet(context, goal, today),
                    child: Text(goal.logLabel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
