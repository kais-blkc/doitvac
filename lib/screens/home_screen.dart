import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../logic/providers.dart';
import '../logic/units.dart';
import '../theme.dart';
import 'goal_form_screen.dart';
import 'goal_screen.dart';
import 'settings_screen.dart';
import 'widgets/goal_menu.dart';
import 'widgets/pressable.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Row(
              children: [
                Expanded(child: Text('Цели', style: ts(26, w: 600))),
                Pressable(
                  scale: .82,
                  child: IconButton(
                    tooltip: 'Настройки',
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ),
                Pressable(
                  scale: .82,
                  child: IconButton(
                    tooltip: 'Новая цель',
                    icon: const Icon(Icons.add, size: 32),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GoalFormScreen()),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...goals.when(
              loading: () => [],
              error: (e, _) => [
                Text(
                  'Не получилось открыть цели: $e',
                  style: ts(15, color: context.p.danger),
                ),
              ],
              data: (list) => list.isEmpty
                  ? [
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(
                          'Пока нет целей. Нажми +, чтобы добавить.',
                          style: ts(15, color: context.p.muted),
                        ),
                      ),
                    ]
                  : [for (final g in list) _GoalCard(g)],
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard(this.goal);
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider(goal.id));
    if (stats == null) return const SizedBox.shrink();
    final color = context.p.accent(goal.color);
    final p = stats.progress ?? 0;
    final t = goal.target;
    const d = Duration(milliseconds: 450);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Semantics(
        button: true,
        child: Pressable(
          scale: .97,
          child: GestureDetector(
            onLongPress: () {
              HapticFeedback.mediumImpact();
              showGoalMenu(context, ref, goal);
            },
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => GoalScreen(goalId: goal.id)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ColoredBox(
                color: context.p.surface,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedFractionallySizedBox(
                        duration: d,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.centerLeft,
                        widthFactor: p,
                        heightFactor: 1,
                        child: ColoredBox(color: color.withValues(alpha: .16)),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 5,
                      child: AnimatedFractionallySizedBox(
                        duration: d,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.centerLeft,
                        widthFactor: p,
                        heightFactor: 1,
                        child: ColoredBox(color: color),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 104),
                      // Справа место под кнопку с тремя точками.
                      padding: const EdgeInsets.fromLTRB(20, 24, 56, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(goal.name, style: ts(19, w: 500)),
                          const SizedBox(height: 8),
                          Text(
                            t == null
                                ? '${fmt(stats.total)} ${goal.short}'
                                : '${fmt(stats.total)} из ${fmt(t)} '
                                      '${goal.unit == 'hours' ? goal.genitive(t) : goal.short}',
                            style: ts(14, color: context.p.muted),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 4,
                      child: Pressable(
                        scale: .82,
                        child: IconButton(
                          tooltip: 'Действия с целью',
                          icon: Icon(Icons.more_vert, color: context.p.muted),
                          onPressed: () => showGoalMenu(context, ref, goal),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
