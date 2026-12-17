import 'package:flutter/services.dart';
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

/// Иконки приложения. Первая — по умолчанию.
/// id совпадает с activity-alias в манифесте и файлом в assets/icons/.
const appIcons = {
  'sisyphus': 'Сизиф',
  'staircase': 'Ступени',
  'mountain_path': 'Тропа',
  'ball_track': 'Рост',
  'climber': 'Подъём',
  'growth_circle': 'Вершина',
};

class AppIconNotifier extends AsyncNotifier<String> {
  static const _channel = MethodChannel('doitvac/icon');

  @override
  Future<String> build() async =>
      await _channel.invokeMethod<String>('get') ?? appIcons.keys.first;

  Future<void> select(String id) async {
    await _channel.invokeMethod<void>('set', id);
    state = AsyncData(id);
  }
}

final appIconProvider =
    AsyncNotifierProvider<AppIconNotifier, String>(AppIconNotifier.new);
