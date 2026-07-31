import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:inventory/data/local/daos/inventory_dao.dart';
import 'package:inventory/data/local/daos/product_dao.dart';
import 'package:inventory/data/local/daos/stock_dao.dart';
import 'package:inventory/data/local/tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Inventories, Categories, Products, ProductCategories, InventoryProducts, StockMovements],
  daos: [InventoryDao, ProductDao, StockDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'inventory'));

  @override
  int get schemaVersion => 1;
}
