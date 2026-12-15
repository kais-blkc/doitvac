import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/settings.dart';
import '../theme.dart';
import 'widgets/color_picker.dart';
import 'widgets/pressable.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(themeSettingsProvider);
    final notifier = ref.read(themeSettingsProvider.notifier);
    final p = context.p;

    Widget option(AppThemeKind kind, String label) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Pressable(
          scale: .98,
          child: ListTile(
            title: Text(label, style: ts(17)),
            selected: s.kind == kind,
            selectedColor: p.ink,
            trailing: s.kind == kind ? Icon(Icons.check, color: p.ink) : null,
            onTap: () => notifier.setKind(kind),
          ),
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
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
                Text('Настройки', style: ts(22, w: 600)),
              ],
            ),
            const SizedBox(height: 24),
            Text('Тема', style: ts(13, color: p.muted)),
            option(AppThemeKind.system, 'Как в системе'),
            option(AppThemeKind.dark, 'Тёмная'),
            option(AppThemeKind.light, 'Светлая'),
            option(AppThemeKind.custom, 'Своя'),
            if (s.kind == AppThemeKind.custom) ...[
              const SizedBox(height: 8),
              Material(
                color: p.surface,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: Pressable(
                  scale: .98,
                  child: ListTile(
                    title: Text('Цвет фона', style: ts(17)),
                    subtitle: Text(
                      'Текст и карточки подстроятся сами',
                      style: ts(13, color: p.muted),
                    ),
                    trailing: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(s.customBg),
                        border: Border.all(color: p.ink, width: 2),
                      ),
                    ),
                    onTap: () async {
                      final c = await pickColor(context, Color(s.customBg));
                      if (c != null) notifier.setCustomBg(c);
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
