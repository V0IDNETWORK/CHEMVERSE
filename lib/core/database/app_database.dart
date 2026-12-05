import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class CalculationHistories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get module => text()();
  TextColumn get inputExpression => text()();
  TextColumn get outputValue => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class FavoriteElements extends Table {
  IntColumn get atomicNumber => integer()();
  TextColumn get symbol => text()();
  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {atomicNumber};
}

class SavedCompounds extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get formula => text()();
  TextColumn get displayName => text().nullable()();
  DateTimeColumn get savedAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [CalculationHistories, FavoriteElements, SavedCompounds])
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor executor) : super(executor);

  AppDatabase.defaults() : super(driftDatabase(name: 'chemverse'));

  @override
  int get schemaVersion => 1;
}
