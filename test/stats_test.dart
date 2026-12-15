import 'package:doitvac/data/database.dart';
import 'package:doitvac/logic/stats.dart';
import 'package:doitvac/logic/units.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Stats', () {
    test('среднее считается по всем дням, включая пустые', () {
      final s = Stats.compute(
          byDay: {100: 35, 103: 35}, startDay: 100, today: 106, target: 320);
      expect(s.total, 70);
      expect(s.average, 10);
      expect(s.finishDay, 106 + 25);
    });

    test('неделя = последние 7 дней вместе с сегодня', () {
      final s = Stats.compute(
          byDay: {93: 100, 94: 5, 100: 7}, startDay: 90, today: 100);
      expect(s.week, 12);
      expect(s.today, 7);
    });

    test('запись задним числом сдвигает начало', () {
      final s = Stats.compute(byDay: {91: 100}, startDay: 100, today: 100);
      expect(s.firstDay, 91);
      expect(s.average, 10);
    });

    test('без финиша нет процента и прогноза', () {
      final s = Stats.compute(byDay: {100: 5}, startDay: 100, today: 100);
      expect(s.progress, isNull);
      expect(s.finishDay, isNull);
    });

    test('перевыполнение упирается в 100%', () {
      final s =
          Stats.compute(byDay: {100: 500}, startDay: 100, today: 100, target: 320);
      expect(s.progress, 1);
      expect(s.finishDay, isNull);
    });

    test('пустая цель не делит на ноль', () {
      final s = Stats.compute(byDay: {}, startDay: 100, today: 100, target: 10);
      expect(s.average, 0);
      expect(s.finishDay, isNull);
    });

    test('день туда и обратно', () {
      final d = DateTime(2026, 12, 15);
      expect(dateOf(dayOf(d)), d);
    });
  });

  group('норма к сроку', () {
    Stats at(Map<int, double> days, {int? deadline, double initial = 0}) =>
        Stats.compute(byDay: days, startDay: 90, today: 100,
            target: 320, initial: initial, deadline: deadline);

    test('остаток делится на дни, включая сегодня и день срока', () {
      expect(at({95: 120}, deadline: 119).neededPerDay, 10);
    });
    test('записи за сегодня норму не меняют', () {
      expect(at({95: 120, 100: 50}, deadline: 119).neededPerDay, 10);
    });
    test('нет срока, срок прошёл или цель достигнута: нормы нет', () {
      expect(at({95: 120}).neededPerDay, isNull);
      expect(at({95: 120}, deadline: 99).neededPerDay, isNull);
      expect(at({95: 320}, deadline: 119).neededPerDay, isNull);
    });
    test('округление вверх', () {
      expect(fmtNeeded(10.2, 'pages'), '11');
      expect(fmtNeeded(2.31, 'km'), '2,4');
    });
    test('начальное значение входит в прогресс, но не в среднее', () {
      final s = at({100: 11}, initial: 149);
      expect(s.total, 160);
      expect(s.progress, .5);
      expect(s.average, 1);
      expect(s.week, 11);
    });
  });

  test('ввод чисел', () {
    expect(parseAmount('2,5'), 2.5);
    expect(parseAmount('-3'), isNull);
    expect(parseAmount('abc'), isNull);
    expect(fmt(2.5), '2,5');
    expect(fmt(12), '12');
  });

  test('склонения после «из»', () {
    const g = Goal(
        id: 1, name: '', unit: 'pages', customUnit: '', color: 0,
        reminder: false, startDay: 0, initial: 0, reminderMinutes: 1260);
    expect(g.genitive(21), 'страницы');
    expect(g.genitive(11), 'страниц');
    expect(g.genitive(320), 'страниц');
  });

  group('база', () {
    late AppDatabase db;
    late int id;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      id = await db.saveGoal(GoalsCompanion.insert(
          name: 'Книга', unit: 'pages', color: 0, startDay: 100));
    });
    tearDown(() => db.close());

    test('записи за один день складываются', () async {
      await db.addAmount(id, 100, 5);
      await db.addAmount(id, 100, 7);
      expect((await db.watchEntries().first).single.amount, 12);
    });

    test('правка заменяет итог, ноль стирает день', () async {
      await db.addAmount(id, 100, 5);
      await db.setAmount(id, 100, 9);
      expect((await db.watchEntries().first).single.amount, 9);
      await db.setAmount(id, 100, 0);
      expect(await db.watchEntries().first, isEmpty);
    });

    test('удаление цели удаляет её записи', () async {
      await db.addAmount(id, 100, 5);
      await db.deleteGoal(id);
      expect(await db.watchEntries().first, isEmpty);
    });

    test('цель без финиша: target можно очистить', () async {
      await db.saveGoal(GoalsCompanion(id: Value(id), target: const Value(5)));
      await db.saveGoal(GoalsCompanion(id: Value(id), target: const Value(null)));
      expect((await db.watchGoals().first).single.target, isNull);
    });
  });
}
