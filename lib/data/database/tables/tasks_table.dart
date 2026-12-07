import 'package:drift/drift.dart';

@DataClassName('TaskRow')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get difficulty => text().withDefault(const Constant('medium'))();
  TextColumn get category => text().withDefault(const Constant('willpower'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get scheduledFor => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}