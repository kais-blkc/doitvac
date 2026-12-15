import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

// Дни храним как номер дня от 1970-01-01: без времени и без сюрпризов с поясами.
class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get unit => text()(); // pages, km, hours, custom
  TextColumn get customUnit => text().withDefault(const Constant(''))();
  RealColumn get target => real().nullable()(); // null = цель без финиша
  IntColumn get deadline => integer().nullable()();
  IntColumn get color => integer()();
  BoolColumn get reminder => boolean().withDefault(const Constant(false))();
  IntColumn get startDay => integer()();
  // Сколько уже было сделано до того, как цель завели в приложении.
  RealColumn get initial => real().withDefault(const Constant(0))();
  // Время напоминания в минутах от полуночи.
  IntColumn get reminderMinutes =>
      integer().withDefault(const Constant(21 * 60))();
}

// Одна строка = итог за один день по одной цели.
@DataClassName('Entry')
class Entries extends Table {
  IntColumn get goalId =>
      integer().references(Goals, #id, onDelete: KeyAction.cascade)();
  IntColumn get day => integer()();
  RealColumn get amount => real()();

  @override
  Set<Column> get primaryKey => {goalId, day};
}

@DriftDatabase(tables: [Goals, Entries])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'doitvac'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(goals, goals.initial);
            await m.addColumn(goals, goals.reminderMinutes);
          }
        },
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  Stream<List<Goal>> watchGoals() =>
      (select(goals)..orderBy([(g) => OrderingTerm.asc(g.id)])).watch();

  Stream<List<Entry>> watchEntries() => select(entries).watch();

  Future<int> saveGoal(GoalsCompanion g) async {
    if (!g.id.present) return into(goals).insert(g);
    await (update(goals)..where((t) => t.id.equals(g.id.value))).write(g);
    return g.id.value;
  }

  Future<void> deleteGoal(int id) =>
      (delete(goals)..where((t) => t.id.equals(id))).go();

  Future<void> addAmount(int goalId, int day, double amount) =>
      into(entries).insert(
        EntriesCompanion.insert(goalId: goalId, day: day, amount: amount),
        onConflict: DoUpdate((old) =>
            EntriesCompanion.custom(amount: old.amount + Variable(amount))),
      );

  Future<void> setAmount(int goalId, int day, double amount) async {
    if (amount <= 0) {
      await (delete(entries)
            ..where((t) => t.goalId.equals(goalId) & t.day.equals(day)))
          .go();
    } else {
      await into(entries).insertOnConflictUpdate(
          EntriesCompanion.insert(goalId: goalId, day: day, amount: amount));
    }
  }
}
