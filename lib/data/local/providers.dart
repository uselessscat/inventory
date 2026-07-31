import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'daos/inventory_dao.dart';
import 'daos/product_dao.dart';
import 'daos/stock_dao.dart';
import 'database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final inventoryDaoProvider = Provider<InventoryDao>((ref) {
  return ref.watch(appDatabaseProvider).inventoryDao;
});

final productDaoProvider = Provider<ProductDao>((ref) {
  return ref.watch(appDatabaseProvider).productDao;
});

final stockDaoProvider = Provider<StockDao>((ref) {
  return ref.watch(appDatabaseProvider).stockDao;
});
