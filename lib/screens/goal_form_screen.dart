import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/database.dart';
import '../logic/providers.dart';
import '../logic/stats.dart';
import '../logic/units.dart';
import '../theme.dart';
import 'widgets/color_picker.dart';
import 'widgets/pressable.dart';

class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, this.goal});
  final Goal? goal; // null = новая цель

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  late final Goal? g = widget.goal;
  late final _name = TextEditingController(text: g?.name);
  late final _custom = TextEditingController(text: g?.customUnit);
  late final _target = TextEditingController(
    text: g?.target == null ? '' : fmt(g!.target!),
  );
  late final _initial = TextEditingController(
    text: g == null || g!.initial == 0 ? '' : fmt(g!.initial),
  );
  late int _minutes = g?.reminderMinutes ?? 21 * 60;
  late String _unit = g?.unit ?? 'pages';
  late int? _deadline = g?.deadline;
  late int _color = g?.color ?? goalColors.first.$2.toARGB32();
  late bool _reminder = g?.reminder ?? false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _custom.dispose();
    _target.dispose();
    _initial.dispose();
    super.dispose();
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    final name = _name.text.trim();
    final targetText = _target.text.trim();
    final target = targetText.isEmpty ? null : parseAmount(targetText);
    if (name.isEmpty) return _say('Напиши название цели');
    if (_unit == 'custom' && _custom.text.trim().isEmpty) {
      return _say('Напиши, в чём считать');
    }
    if (targetText.isNotEmpty && (target == null || target <= 0)) {
      return _say(
        'Цель должна быть числом больше нуля. Или оставь поле пустым',
      );
    }

    final initialText = _initial.text.trim();
    final initial = initialText.isEmpty ? 0.0 : parseAmount(initialText);
    if (initial == null) {
      return _say(
        'Начальное значение должно быть числом. Или оставь поле пустым',
      );
    }

    setState(() => _busy = true);
    final id = await ref
        .read(dbProvider)
        .saveGoal(
          GoalsCompanion(
            id: g == null ? const Value.absent() : Value(g!.id),
            name: Value(name),
            unit: Value(_unit),
            customUnit: Value(_custom.text.trim()),
            target: Value(target),
            initial: Value(initial),
            reminderMinutes: Value(_minutes),
            deadline: Value(_deadline),
            color: Value(_color),
            reminder: Value(_reminder),
            startDay: Value(g?.startDay ?? ref.read(todayProvider)),
          ),
        );
    final reminders = ref.read(remindersProvider);
    try {
      if (_reminder) {
        if (!await reminders.enable(id, name, _minutes)) {
          throw Exception('permission denied');
        }
      } else if (g?.reminder ?? false) {
        await reminders.disable(id);
      }
    } catch (e) {
      debugPrint('reminder: $e');
      if (_reminder) {
        await ref
            .read(dbProvider)
            .saveGoal(
              GoalsCompanion(id: Value(id), reminder: const Value(false)),
            );
        if (mounted) {
          _say(
            'Цель сохранена, но напоминание не включилось. '
            'Проверь разрешение на уведомления',
          );
        }
      }
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: context.p.surface,
        title: Text('Удалить «${g!.name}»?', style: ts(20, w: 600)),
        content: Text(
          'Все записи по этой цели тоже удалятся.',
          style: ts(15, color: context.p.muted),
        ),
        actions: [
          Pressable(
            scale: .94,
            child: TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Отмена'),
            ),
          ),
          Pressable(
            scale: .94,
            child: TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(
                'Удалить',
                style: ts(15, w: 500, color: context.p.danger),
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final nav = Navigator.of(context);
    final db = ref.read(dbProvider);
    if (g!.reminder) {
      try {
        await ref.read(remindersProvider).disable(g!.id);
      } catch (e) {
        debugPrint('reminder: $e');
      }
    }
    nav.popUntil((r) => r.isFirst);
    await db.deleteGoal(g!.id);
  }

  Future<void> _pickDate() async {
    final today = dateOf(ref.read(todayProvider));
    final current = _deadline == null ? today : dateOf(_deadline!);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: current.isBefore(today) ? current : today,
      lastDate: DateTime(today.year + 20),
    );
    if (picked != null) setState(() => _deadline = dayOf(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minutes ~/ 60, minute: _minutes % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _minutes = picked.hour * 60 + picked.minute);
    }
  }

  Widget _swatch(
    String name,
    Color c,
    bool selected,
    VoidCallback onTap, {
    Widget? child,
  }) => Semantics(
    button: true,
    selected: selected,
    label: name,
    child: Pressable(
      scale: .88,
      child: GestureDetector(
        key: ValueKey('color-$name'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 2,
              color: selected ? context.p.ink : Colors.transparent,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c,
              border: Border.all(color: context.p.ink.withValues(alpha: .15)),
            ),
            child: child,
          ),
        ),
      ),
    ),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: ts(13, color: context.p.muted)),
  );

  Widget _field(
    TextEditingController c, {
    String? hint,
    bool number = false,
    Key? key,
  }) => TextField(
    key: key,
    controller: c,
    style: ts(17),
    cursorColor: context.p.accent(_color),
    keyboardType: number
        ? const TextInputType.numberWithOptions(decimal: true)
        : null,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: ts(17, color: context.p.muted),
      filled: true,
      fillColor: context.p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final color = p.accent(_color);
    final custom = !goalColors.any((e) => e.$2.toARGB32() == _color);
    const units = [
      ('pages', 'Страницы'),
      ('km', 'Км'),
      ('hours', 'Часы'),
      ('custom', 'Своё'),
    ];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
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
                  Text(
                    g == null ? 'Новая цель' : 'Настройка цели',
                    style: ts(22, w: 600),
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 24),
                  children: [
                    _label('Название'),
                    _field(
                      _name,
                      hint: 'Атомные привычки',
                      key: const Key('name'),
                    ),
                    const SizedBox(height: 22),
                    _label('Что считаем'),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          for (final (i, u) in units.indexed) ...[
                            if (i > 0) const SizedBox(width: 4),
                            // Ширина по длине слова, иначе «Страницы» не влезает.
                            Expanded(
                              flex: u.$2.length + 4,
                              child: Pressable(
                                scale: .94,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    backgroundColor: _unit == u.$1
                                        ? color
                                        : Colors.transparent,
                                    foregroundColor: _unit == u.$1
                                        ? onColor(color)
                                        : p.ink,
                                    textStyle: ts(15, w: 500),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () => setState(() => _unit = u.$1),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(u.$2),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_unit == 'custom') ...[
                      const SizedBox(height: 8),
                      _field(_custom, hint: 'уроков'),
                    ],
                    const SizedBox(height: 22),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('Цель'),
                              _field(
                                _target,
                                hint: 'Без финиша',
                                number: true,
                                key: const Key('target'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('Срок'),
                              Pressable(
                                child: Material(
                                  color: p.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: _pickDate,
                                    child: SizedBox(
                                      height: 52,
                                      child: Row(
                                        children: [
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Text(
                                              _deadline == null
                                                  ? 'Без срока'
                                                  : DateFormat(
                                                      'd MMMM',
                                                      'ru',
                                                    ).format(
                                                      dateOf(_deadline!),
                                                    ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: ts(
                                                17,
                                                color: _deadline == null
                                                    ? p.muted
                                                    : p.ink,
                                              ),
                                            ),
                                          ),
                                          if (_deadline != null)
                                            Pressable(
                                              scale: .82,
                                              child: IconButton(
                                                tooltip: 'Убрать срок',
                                                icon: Icon(
                                                  Icons.close,
                                                  size: 18,
                                                  color: p.muted,
                                                ),
                                                onPressed: () => setState(
                                                  () => _deadline = null,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _label('Начальное значение'),
                    _field(
                      _initial,
                      hint: 'Сколько уже сделано',
                      number: true,
                      key: const Key('initial'),
                    ),
                    const SizedBox(height: 22),
                    _label('Цвет'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final (name, c) in goalColors)
                          _swatch(
                            name,
                            c,
                            c.toARGB32() == _color,
                            () => setState(() => _color = c.toARGB32()),
                          ),
                        _swatch(
                          'Свой цвет',
                          custom ? Color(_color) : p.surface,
                          custom,
                          () async {
                            final c = await pickColor(context, Color(_color));
                            if (c != null && mounted) {
                              setState(() => _color = c.toARGB32());
                            }
                          },
                          child: Icon(
                            Icons.colorize,
                            size: 20,
                            color: custom ? onColor(Color(_color)) : p.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.only(left: 16, right: 8),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text('Напоминание', style: ts(17))),
                          if (_reminder)
                            Pressable(
                              scale: .94,
                              child: TextButton(
                                key: const Key('time'),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(64, 44),
                                  foregroundColor: color,
                                  textStyle: ts(17, w: 500),
                                ),
                                onPressed: _pickTime,
                                child: Text(
                                  '${'${_minutes ~/ 60}'.padLeft(2, '0')}:${'${_minutes % 60}'.padLeft(2, '0')}',
                                ),
                              ),
                            ),
                          Switch(
                            value: _reminder,
                            activeTrackColor: color,
                            activeThumbColor: onColor(color),
                            onChanged: (v) => setState(() => _reminder = v),
                          ),
                        ],
                      ),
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
                    onPressed: _busy ? null : _save,
                    child: const Text('Сохранить'),
                  ),
                ),
              ),
              if (g != null) ...[
                const SizedBox(height: 8),
                Pressable(
                  scale: .94,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      foregroundColor: p.danger,
                      textStyle: ts(15, w: 500),
                    ),
                    onPressed: _busy ? null : _delete,
                    child: const Text('Удалить цель'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
