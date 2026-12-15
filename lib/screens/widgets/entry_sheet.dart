import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/database.dart';
import '../../logic/providers.dart';
import '../../logic/stats.dart';
import '../../logic/units.dart';
import '../../theme.dart';
import 'pressable.dart';

/// edit = false: прибавить к дню. edit = true: задать итог за день (0 стирает).
Future<void> showEntrySheet(
  BuildContext context,
  Goal goal,
  int day, {
  bool edit = false,
}) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: context.p.surface,
  builder: (_) => _EntrySheet(goal: goal, day: day, edit: edit),
);

class _EntrySheet extends ConsumerStatefulWidget {
  const _EntrySheet({
    required this.goal,
    required this.day,
    required this.edit,
  });
  final Goal goal;
  final int day;
  final bool edit;

  @override
  ConsumerState<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<_EntrySheet> {
  late final TextEditingController _input;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final old = ref.read(daysProvider(widget.goal.id))[widget.day];
    _input = TextEditingController(
      text: widget.edit && old != null ? fmt(old) : '',
    );
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save(double value) async {
    setState(() => _saving = true);
    final db = ref.read(dbProvider);
    widget.edit
        ? await db.setAmount(widget.goal.id, widget.day, value)
        : await db.addAmount(widget.goal.id, widget.day, value);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final color = p.accent(widget.goal.color);
    final date = DateFormat('d MMMM', 'ru').format(dateOf(widget.day));
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.edit ? 'Всего за $date' : 'Сколько сегодня?',
                style: ts(15, color: p.muted),
              ),
              TextField(
                key: const Key('amount'),
                controller: _input,
                autofocus: true,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                cursorColor: color,
                style: ts(56, w: 500, color: color),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: '0',
                  hintStyle: ts(56, w: 500, color: p.emptyCell),
                ),
                onChanged: (_) => setState(() {}),
              ),
              Text(widget.goal.short, style: ts(15, color: p.muted)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  for (final q in widget.goal.quick)
                    Pressable(
                      scale: .94,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(72, 44),
                          backgroundColor: p.bg,
                          foregroundColor: p.ink,
                          textStyle: ts(15, w: 500),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => setState(
                          () => _input.text = fmt(
                            (parseAmount(_input.text) ?? 0) + q,
                          ),
                        ),
                        child: Text('+${fmt(q)}'),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: Pressable(
                  scale: .97,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: onColor(color),
                      disabledBackgroundColor: p.emptyCell,
                      textStyle: ts(17, w: 500),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _saving || !_valid ? null : () => _save(_value!),
                    child: const Text('Сохранить'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double? get _value =>
      widget.edit && _input.text.trim().isEmpty ? 0 : parseAmount(_input.text);

  bool get _valid => _value != null && (widget.edit || _value! > 0);
}
