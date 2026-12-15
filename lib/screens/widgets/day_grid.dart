import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../logic/stats.dart';
import '../../logic/units.dart';
import '../../theme.dart';
import 'pressable.dart';

/// Две недели клетками. Свайп вправо листает в прошлое.
class DayGrid extends StatelessWidget {
  const DayGrid({
    super.key,
    required this.days,
    required this.today,
    required this.firstDay,
    required this.color,
    required this.onTap,
  });

  final Map<int, double> days;
  final int today, firstDay;
  final Color color;
  final void Function(int day) onTap;

  @override
  Widget build(BuildContext context) {
    final monday = today - (dateOf(today).weekday - 1);
    final start = monday - 7;
    // Плюс две страницы до начала цели, чтобы можно было записать задним числом.
    final pages = (max(0, start - firstDay) / 14).ceil() + 3;
    final peak = days.values.fold(0.0, max);

    return LayoutBuilder(
      builder: (context, c) {
        final cell = (c.maxWidth - 6 * 6) / 7;
        return SizedBox(
          height: 24 + cell * 2 + 6 + 4,
          child: PageView.builder(
            reverse: true,
            clipBehavior: Clip.none,
            itemCount: pages,
            itemBuilder: (_, page) {
              final from = start - page * 14;
              return Column(
                children: [
                  SizedBox(
                    height: 24,
                    child: Row(
                      children: [
                        for (final (i, d) in [
                          'Пн',
                          'Вт',
                          'Ср',
                          'Чт',
                          'Пт',
                          'Сб',
                          'Вс',
                        ].indexed) ...[
                          if (i > 0) const SizedBox(width: 6),
                          SizedBox(
                            width: cell,
                            child: Text(
                              d,
                              textAlign: TextAlign.center,
                              textScaler: TextScaler.noScaling,
                              style: ts(12, w: 500, color: context.p.muted),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  for (var week = 0; week < 2; week++) ...[
                    if (week > 0) const SizedBox(height: 6),
                    Row(
                      children: [
                        for (var i = 0; i < 7; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          SizedBox.square(
                            dimension: cell,
                            child: _cell(context.p, from + week * 7 + i, peak),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _cell(Palette p, int day, double peak) {
    if (day > today) return const SizedBox.shrink();
    final v = days[day] ?? 0;
    final share = peak > 0 ? v / peak : 0;
    final fill = v == 0
        ? p.emptyCell
        : share >= .75
        ? color
        : Color.lerp(p.bg, color, share >= .5 ? .52 : .22)!;
    return Semantics(
      button: true,
      label: '${DateFormat('d MMMM', 'ru').format(dateOf(day))}, ${fmt(v)}',
      excludeSemantics: true,
      child: Pressable(
        scale: .9,
        child: GestureDetector(
          key: ValueKey('day-$day'),
          onTap: () => onTap(day),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(8),
            ),
            foregroundDecoration: day == today
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.ink, width: 2),
                  )
                : null,
            child: v == 0
                ? null
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      fmt(v),
                      style: ts(13, w: 600, color: onColor(fill)),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
