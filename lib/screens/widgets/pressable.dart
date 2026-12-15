import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Эффект нажатия: пока палец держит, элемент чуть ужимается и притухает.
/// Сами нажатия не обрабатывает, это делает [child].
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.scale = .96});

  final Widget child;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  // Пальцы, которые уже забрал вложенный Pressable (например ⋮ на карточке).
  static final _claimed = <int>{};

  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 220),
  );
  int? _pointer;
  Offset _start = Offset.zero;

  bool get _enabled => switch (widget.child) {
    ButtonStyleButton b => b.enabled,
    IconButton b => b.onPressed != null,
    _ => true,
  };

  void _down(PointerDownEvent e) {
    if (!_enabled || _pointer != null || !_claimed.add(e.pointer)) return;
    _pointer = e.pointer;
    _start = e.position;
    _c.forward();
  }

  void _move(PointerMoveEvent e) {
    // Палец поехал: это скролл или свайп, а не нажатие.
    if (e.pointer == _pointer && (e.position - _start).distance > kTouchSlop) {
      _release(e.pointer, tapped: false);
    }
  }

  void _release(int pointer, {required bool tapped}) {
    _claimed.remove(pointer);
    if (pointer != _pointer) return;
    _pointer = null;
    if (tapped && _c.status == AnimationStatus.forward) {
      // Быстрый тап: даём эффекту доиграть, иначе его не видно.
      _c.forward().then((_) {
        if (mounted && _pointer == null) _c.reverse();
      });
    } else {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    if (_pointer != null) _claimed.remove(_pointer);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: (e) => _release(e.pointer, tapped: true),
      onPointerCancel: (e) => _release(e.pointer, tapped: false),
      child: AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final t = Curves.easeOutCubic.transform(_c.value);
          return Opacity(
            opacity: 1 - .2 * t,
            child: Transform.scale(
              scale: still ? 1 : 1 - (1 - widget.scale) * t,
              child: child,
            ),
          );
        },
      ),
    );
  }
}
