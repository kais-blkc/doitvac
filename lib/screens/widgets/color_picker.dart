import 'package:flutter/material.dart';

import '../../theme.dart';
import 'pressable.dart';

Future<Color?> pickColor(BuildContext context, Color initial) =>
    showDialog<Color>(
      context: context,
      builder: (_) => _ColorDialog(initial: initial),
    );

class _ColorDialog extends StatefulWidget {
  const _ColorDialog({required this.initial});
  final Color initial;

  @override
  State<_ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends State<_ColorDialog> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);
  late final _hex = TextEditingController(text: _hexOf(widget.initial));
  bool _hexValid = true;

  static String _hexOf(Color c) =>
      (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _set(HSVColor v) => setState(() {
    _hsv = v;
    _hexValid = true;
    _hex.text = _hexOf(v.toColor());
  });

  void _typed(String s) => setState(() {
    final t = s.trim().replaceFirst('#', '');
    _hexValid = RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(t);
    if (_hexValid) {
      _hsv = HSVColor.fromColor(Color(0xFF000000 | int.parse(t, radix: 16)));
    }
  });

  Widget _area({
    required double height,
    required void Function(double x, double y) onChange,
    required List<Gradient> layers,
    required Alignment thumb,
    required String label,
  }) => Semantics(
    label: label,
    child: LayoutBuilder(
      builder: (_, c) {
        void at(Offset o) => onChange(
          (o.dx / c.maxWidth).clamp(0.0, 1.0),
          (o.dy / height).clamp(0.0, 1.0),
        );
        return GestureDetector(
          onTapDown: (d) => at(d.localPosition),
          onPanStart: (d) => at(d.localPosition),
          onPanUpdate: (d) => at(d.localPosition),
          child: SizedBox(
            height: height,
            width: c.maxWidth,
            child: Stack(
              children: [
                for (final g in layers)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: g,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                Align(
                  alignment: thumb,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [
                        BoxShadow(color: Colors.black45, spreadRadius: 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final color = _hsv.toColor();
    return Dialog(
      backgroundColor: p.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 348),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Свой цвет', style: ts(20, w: 600)),
              ),
              const SizedBox(height: 20),
              _area(
                height: 180,
                label: 'Насыщенность и яркость',
                thumb: Alignment(_hsv.saturation * 2 - 1, 1 - _hsv.value * 2),
                onChange: (x, y) =>
                    _set(_hsv.withSaturation(x).withValue(1 - y)),
                layers: [
                  LinearGradient(
                    colors: [
                      Colors.white,
                      HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor(),
                    ],
                  ),
                  const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _area(
                height: 32,
                label: 'Оттенок',
                thumb: Alignment(_hsv.hue / 180 - 1, 0),
                onChange: (x, _) => _set(_hsv.withHue(x * 359.9)),
                layers: [
                  LinearGradient(
                    colors: [
                      for (var h = 0; h <= 360; h += 60)
                        HSVColor.fromAHSV(1, h % 360, 1, 1).toColor(),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      border: Border.all(color: p.ink.withValues(alpha: .3)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('hex'),
                      controller: _hex,
                      onChanged: _typed,
                      style: ts(17),
                      decoration: InputDecoration(
                        prefixText: '# ',
                        errorText: _hexValid
                            ? null
                            : '6 символов, например 5CA8F0',
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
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
                      onPressed: _hexValid
                          ? () => Navigator.pop(context, color)
                          : null,
                      child: const Text('Выбрать'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
