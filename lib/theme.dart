import 'package:flutter/material.dart';

/// Цвета интерфейса. В виджетах доступны как `context.p`.
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.surface,
    required this.emptyCell,
    required this.ink,
    required this.muted,
    required this.danger,
  });

  final Color bg, surface, emptyCell, ink, muted, danger;

  static const dark = Palette(
    bg: Color(0xFF1A1E27),
    surface: Color(0xFF232833),
    emptyCell: Color(0xFF2A303C),
    ink: Color(0xFFF1F3F6),
    muted: Color(0xFF9AA3B2),
    danger: Color(0xFFF07A5C),
  );

  static const light = Palette(
    bg: Color(0xFFEDF0F4),
    surface: Color(0xFFFFFFFF),
    emptyCell: Color(0xFFDDE2EA),
    ink: Color(0xFF131A26),
    muted: Color(0xFF4F5866),
    danger: Color(0xFFA8381F),
  );

  /// Вся палитра из одного цвета фона.
  factory Palette.from(Color bg) {
    final ink = onColor(bg);
    final isDark = ink == Colors.white;
    return Palette(
      bg: bg,
      surface: isDark
          ? Color.lerp(bg, Colors.white, .05)!
          : Color.lerp(bg, Colors.white, .6)!,
      emptyCell: Color.lerp(bg, ink, .09)!,
      ink: ink,
      muted: readable(Color.lerp(ink, bg, .3)!, bg, 4.5),
      danger: readable(dark.danger, bg, 3),
    );
  }

  Brightness get brightness => ThemeData.estimateBrightnessForColor(bg);

  /// Цвет цели, при необходимости сдвинутый так, чтобы читался на этом фоне.
  Color accent(int value) => readable(Color(value), bg, 3);

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) => other == null
      ? this
      : Palette(
          bg: Color.lerp(bg, other.bg, t)!,
          surface: Color.lerp(surface, other.surface, t)!,
          emptyCell: Color.lerp(emptyCell, other.emptyCell, t)!,
          ink: Color.lerp(ink, other.ink, t)!,
          muted: Color.lerp(muted, other.muted, t)!,
          danger: Color.lerp(danger, other.danger, t)!,
        );
}

extension PaletteOf on BuildContext {
  Palette get p => Theme.of(this).extension<Palette>()!;
}

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
  return x > y ? x / y : y / x;
}

/// Текст поверх заливки: тёмный или белый, смотря что читается лучше.
Color onColor(Color fill) {
  const darkInk = Color(0xFF12151C);
  return contrast(fill, darkInk) >= contrast(fill, Colors.white)
      ? darkInk
      : Colors.white;
}

Color readable(Color c, Color bg, double min) {
  final to = onColor(bg);
  for (var t = 0.0; t < 1; t += .05) {
    final x = Color.lerp(c, to, t)!;
    if (contrast(x, bg) >= min) return x;
  }
  return to;
}

const goalColors = <(String, Color)>[
  ('Голубой', Color(0xFF5CA8F0)),
  ('Янтарный', Color(0xFFF0B44C)),
  ('Коралловый', Color(0xFFF07A5C)),
  ('Мятный', Color(0xFF4CC9A0)),
  ('Фиолетовый', Color(0xFFA98BF0)),
  ('Розовый', Color(0xFFF07AB4)),
];

// Onest — вариативный шрифт, поэтому вес задаём и осью wght.
// Без color текст берёт цвет из темы.
TextStyle ts(double size,
        {int w = 400, Color? color, double? spacing, double? height}) =>
    TextStyle(
      fontFamily: 'Onest',
      fontSize: size,
      fontWeight: FontWeight.values[w ~/ 100 - 1],
      fontVariations: [FontVariation('wght', w.toDouble())],
      color: color,
      letterSpacing: spacing,
      height: height,
    );

ThemeData appTheme(Palette p) => ThemeData(
      brightness: p.brightness,
      fontFamily: 'Onest',
      scaffoldBackgroundColor: p.bg,
      splashFactory: NoSplash.splashFactory,
      extensions: [p],
      colorScheme: (p.brightness == Brightness.dark
              ? const ColorScheme.dark()
              : const ColorScheme.light())
          .copyWith(
        primary: p.ink,
        onPrimary: p.bg,
        surface: p.bg,
        onSurface: p.ink,
        onSurfaceVariant: p.muted,
        surfaceContainerHigh: p.surface,
        surfaceContainerHighest: p.emptyCell,
      ),
    );
