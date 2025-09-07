import 'package:catat_jajan/models/cycle_totals.dart';
import 'package:catat_jajan/models/tables/cut_off.dart';
import 'package:drift/drift.dart';
import 'package:catat_jajan/models/tables/category.dart';
import 'package:catat_jajan/models/tables/transaction.dart';
import 'package:catat_jajan/models/transaction_with_category.dart';
import 'connection_io.dart' if (dart.library.html) 'connection_web.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Categories, Transactions, CutOffs])
class AppDb extends _$AppDb {
  AppDb() : super(_openConnection());

  static AppDb? _instance; // singleton instance

  static AppDb get instance {
    _instance ??= AppDb();
    return _instance!;
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // optional: seed cutoff row
      await into(cutOffs).insert(CutOffsCompanion.insert(day: 1));
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // when adding CutOffs to an existing app
        await m.createTable(cutOffs);

        // (re)create indexes if you added them after initial release
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_tx_date ON transactions(transaction_date);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_tx_cat ON transactions(category_id);',
        );

        // optional: trigger to auto-update updatedAt on any UPDATE
        await customStatement('''
          CREATE TRIGGER IF NOT EXISTS trg_tx_updated_at
          AFTER UPDATE ON transactions
          FOR EACH ROW
          BEGIN
            UPDATE transactions SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
          END;
        ''');
        await customStatement('''
          CREATE TRIGGER IF NOT EXISTS trg_cat_updated_at
          AFTER UPDATE ON categories
          FOR EACH ROW
          BEGIN
            UPDATE categories SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
          END;
        ''');
      }
    },
  );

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

  Future<int> deleteTransactionRepo(int id) {
    return (delete(transactions)..where((t) => t.id.equals(id))).go();
  }

  Future<int> softDeleteTransactionRepo(int id) {
    return (update(transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(deletedAt: Value(DateTime.now())),
    );
  }

  // CRUD CUTOFF
  /// Insert or update the only row (id=1)
  Future<void> upsertCutOff(int day) async {
    await into(cutOffs).insertOnConflictUpdate(
      CutOffsCompanion(
        // id omitted is fine because default(1) is used; include for clarity:
        id: const Value(1),
        day: Value(day),
      ),
    );
  }

  Future<CutOff?> getCutOff() =>
      (select(cutOffs)..where((t) => t.id.equals(1))).getSingleOrNull();

  Stream<CutOff?> watchCutOff() =>
      (select(cutOffs)..where((t) => t.id.equals(1))).watchSingleOrNull();

  // TOTAL BASED ON CUTOFF DAY
  Stream<CycleTotals> watchCycleTotals(DateTime start, DateTime endExclusive) {
    // 1 = income, 2 = expense (change if your app uses different codes)
    const incomeType = 1;
    const expenseType = 2;

    final sql =
        '''
    SELECT
      COALESCE(SUM(CASE WHEN categories.type = $incomeType THEN transactions.amount ELSE 0 END), 0) AS income,
      COALESCE(SUM(CASE WHEN categories.type = $expenseType THEN transactions.amount ELSE 0 END), 0) AS expense
    FROM transactions
    INNER JOIN categories ON categories.id = transactions.category_id
    WHERE transactions.transaction_date >= ? AND transactions.transaction_date < ?
  ''';

    return customSelect(
      sql,
      variables: [
        Variable.withDateTime(start),
        Variable.withDateTime(endExclusive),
      ],
      readsFrom: {transactions, categories},
    ).watchSingle().map((row) {
      final inc = row.data['income'] as int? ?? 0;
      final exp = row.data['expense'] as int? ?? 0;
      return CycleTotals(income: inc, expense: exp);
    });
  }
}

LazyDatabase _openConnection() {
  // LazyDatabase takes a Future<DatabaseConnection> Function()
  return LazyDatabase(() => constructDb());
}
