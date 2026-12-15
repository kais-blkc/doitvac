import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../logic/providers.dart';
import '../../theme.dart';
import '../goal_form_screen.dart';
import 'entry_sheet.dart';
import 'pressable.dart';

enum _Action { log, rename, settings, delete }

/// Меню цели: открывается долгим тапом по карточке и кнопкой с тремя точками.
Future<void> showGoalMenu(
  BuildContext context,
  WidgetRef ref,
  Goal goal,
) async {
  final p = context.p;
  Widget item(
    BuildContext c,
    _Action a,
    IconData icon,
    String label, [
    Color? color,
  ]) => Pressable(
    scale: .98,
    child: ListTile(
      leading: Icon(icon, color: color ?? p.ink),
      title: Text(label, style: ts(17, color: color ?? p.ink)),
      onTap: () => Navigator.pop(c, a),
    ),
  );

  final action = await showModalBottomSheet<_Action>(
    context: context,
    backgroundColor: p.surface,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(
                goal.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(15, color: p.muted),
              ),
            ),
            item(c, _Action.log, Icons.add, 'Записать прогресс'),
            item(c, _Action.rename, Icons.edit_outlined, 'Переименовать'),
            item(c, _Action.settings, Icons.tune, 'Настройки цели'),
            item(c, _Action.delete, Icons.delete_outline, 'Удалить', p.danger),
          ],
        ),
      ),
    ),
  );
  if (action == null || !context.mounted) return;

  final db = ref.read(dbProvider);
  final reminders = ref.read(remindersProvider);
  switch (action) {
    case _Action.log:
      await showEntrySheet(context, goal, ref.read(todayProvider));
    case _Action.settings:
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => GoalFormScreen(goal: goal)),
      );
    case _Action.rename:
      final name = await showDialog<String>(
        context: context,
        builder: (_) => _RenameDialog(goal.name),
      );
      if (name == null || name == goal.name) return;
      await db.saveGoal(GoalsCompanion(id: Value(goal.id), name: Value(name)));
      if (goal.reminder) {
        // Название стоит в заголовке уведомления, поэтому ставим его заново.
        try {
          await reminders.enable(goal.id, name, goal.reminderMinutes);
        } catch (e) {
          debugPrint('reminder: $e');
        }
      }
    case _Action.delete:
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: p.surface,
          title: Text('Удалить «${goal.name}»?', style: ts(20, w: 600)),
          content: Text(
            'Все записи по этой цели тоже удалятся.',
            style: ts(15, color: p.muted),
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
                child: Text('Удалить', style: ts(15, w: 500, color: p.danger)),
              ),
            ),
          ],
        ),
      );
      if (ok != true) return;
      if (goal.reminder) {
        try {
          await reminders.disable(goal.id);
        } catch (e) {
          debugPrint('reminder: $e');
        }
      }
      await db.deleteGoal(goal.id);
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog(this.initial);
  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: context.p.surface,
    title: Text('Переименовать', style: ts(20, w: 600)),
    content: TextField(
      key: const Key('rename'),
      controller: _name,
      autofocus: true,
      style: ts(17),
      textCapitalization: TextCapitalization.sentences,
      onSubmitted: (_) => _submit(),
      onChanged: (_) => setState(() {}),
    ),
    actions: [
      Pressable(
        scale: .94,
        child: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
      ),
      Pressable(
        scale: .94,
        child: TextButton(
          onPressed: _name.text.trim().isEmpty ? null : _submit,
          child: const Text('Сохранить'),
        ),
      ),
    ],
  );
}
