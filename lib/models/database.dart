import 'package:drift/drift.dart';
import 'package:catat_jajan/models/tables/category.dart';
import 'package:catat_jajan/models/tables/transaction.dart';
import 'package:catat_jajan/models/transaction_with_category.dart';
import 'connection_io.dart' if (dart.library.html) 'connection_web.dart';

part 'database.g.dart';

@DriftDatabase(include: {'tables.drif'}, tables: [Categories, Transactions])
class AppDb extends _$AppDb {
  AppDb() : super(_openConnection());

  static AppDb? _instance; // singleton instance

  static AppDb get instance {
    _instance ??= AppDb();
    return _instance!;
  }

  @override
  int get schemaVersion => 1;

  // CRUD CATEGORY
  Future<List<Category>> getAllCategoryRepo(int type) async {
    return await (select(
      categories,
    )..where((tbl) => tbl.type.equals(type))).get();
  }

  Future updateCategoryRepo(int id, String name) async {
    return (update(categories)..where((tbl) => tbl.id.equals(id))).write(
      CategoriesCompanion(name: Value(name)),
    );
  }

  Future deleteCategoryRepo(int id) async {
    return (delete(categories)..where((tbl) => tbl.id.equals(id))).go();
  }

  // CRUD TRANSAKSI
  Stream<List<TransactionWithCategory>> getTransactionByDateRepo(
    DateTime date,
  ) {
    final query = (select(transactions).join([
      innerJoin(categories, categories.id.equalsExp(transactions.categoryId)),
    ])..where(transactions.transactionDate.equals(date)));
    return query.watch().map((rows) {
      return rows.map((row) {
        return TransactionWithCategory(
          row.readTable(transactions),
          row.readTable(categories),
        );
      }).toList();
    });
  }
}

LazyDatabase _openConnection() {
  // LazyDatabase takes a Future<DatabaseConnection> Function()
  return LazyDatabase(() => constructDb());
}
