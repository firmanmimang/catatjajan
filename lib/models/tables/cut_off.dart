import 'package:drift/drift.dart';

@DataClassName('CutOff')
class CutOffs extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get day => integer()();
  @override
  Set<Column> get primaryKey => {id};
}
