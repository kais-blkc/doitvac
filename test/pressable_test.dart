import 'package:doitvac/screens/widgets/pressable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double opacityOf(WidgetTester t, Key key) => t
      .widget<Opacity>(find
          .descendant(of: find.byKey(key), matching: find.byType(Opacity))
          .first)
      .opacity;

  const outer = Key('outer'), inner = Key('inner');

  Future<void> pump(WidgetTester t, {VoidCallback? onPressed}) =>
      t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ListView(children: [
            Pressable(
              key: outer,
              child: SizedBox(
                height: 120,
                child: ColoredBox(
                  color: Colors.blue,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Pressable(
                      key: inner,
                      child: IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: onPressed),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2000),
          ]),
        ),
      ));

  testWidgets('держим: нажато, отпустили: вернулось', (t) async {
    await pump(t);
    final g = await t.startGesture(const Offset(100, 60));
    await t.pumpAndSettle();
    expect(opacityOf(t, outer), closeTo(.8, .001));
    await g.up();
    await t.pumpAndSettle();
    expect(opacityOf(t, outer), 1);
  });

  testWidgets('скролл снимает нажатие', (t) async {
    await pump(t);
    final g = await t.startGesture(const Offset(100, 100));
    await t.pumpAndSettle();
    await g.moveBy(const Offset(0, -40));
    await t.pumpAndSettle();
    expect(opacityOf(t, outer), 1);
    await g.up();
  });

  testWidgets('кнопка внутри карточки не жмёт карточку', (t) async {
    await pump(t, onPressed: () {});
    final g = await t.startGesture(t.getCenter(find.byType(IconButton)));
    await t.pumpAndSettle();
    expect(opacityOf(t, inner), closeTo(.8, .001));
    expect(opacityOf(t, outer), 1);
    await g.up();
    await t.pumpAndSettle();
  });

  testWidgets('выключенная кнопка не реагирует', (t) async {
    await pump(t);
    final g = await t.startGesture(t.getCenter(find.byType(IconButton)));
    await t.pumpAndSettle();
    expect(opacityOf(t, inner), 1);
    await g.up();
    await t.pumpAndSettle();
  });
}
