import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeKind { system, dark, light, custom }

final prefsProvider = Provider<SharedPreferences>(
    (_) => throw UnimplementedError('подставляется в main()'));

class ThemeSettings {
  const ThemeSettings(this.kind, this.customBg);
  final AppThemeKind kind;
  final int customBg;
}

class ThemeSettingsNotifier extends Notifier<ThemeSettings> {
  @override
  ThemeSettings build() {
    final prefs = ref.watch(prefsProvider);
    return ThemeSettings(
      AppThemeKind.values.asNameMap()[prefs.getString('theme')] ??
          AppThemeKind.dark,
      prefs.getInt('themeBg') ?? 0xFF102A2C,
    );
  }

  void setKind(AppThemeKind kind) {
    state = ThemeSettings(kind, state.customBg);
    ref.read(prefsProvider).setString('theme', kind.name);
  }

  void setCustomBg(Color color) {
    state = ThemeSettings(AppThemeKind.custom, color.toARGB32());
    ref.read(prefsProvider)
      ..setString('theme', AppThemeKind.custom.name)
      ..setInt('themeBg', color.toARGB32());
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
        ThemeSettingsNotifier.new);
