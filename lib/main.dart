import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'logic/providers.dart';
import 'logic/settings.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru');
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const App(),
  ));
}

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => ref.read(todayProvider.notifier).refresh(),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(themeSettingsProvider);
    final (light, dark) = switch (s.kind) {
      AppThemeKind.system => (Palette.light, Palette.dark),
      AppThemeKind.dark => (Palette.dark, Palette.dark),
      AppThemeKind.light => (Palette.light, Palette.light),
      AppThemeKind.custom => (
          Palette.from(Color(s.customBg)),
          Palette.from(Color(s.customBg))
        ),
    };
    return MaterialApp(
        title: 'DoItVac',
        debugShowCheckedModeBanner: false,
        theme: appTheme(light),
        darkTheme: appTheme(dark),
        // Иконки статус-бара под цвет фона.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: context.p.brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: child!,
        ),
        locale: const Locale('ru'),
        supportedLocales: const [Locale('ru')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomeScreen(),
      );
  }
}
