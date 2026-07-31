import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/local/providers.dart';
import 'package:inventory/domain/inventory/inventory_export_repository.dart';
import 'package:inventory/domain/inventory/inventory_repository.dart';
import 'package:inventory/domain/product/product_repository.dart';
import 'package:inventory/domain/stock/stock_repository.dart';

import 'inventory_export_repository_impl.dart';
import 'inventory_repository_impl.dart';
import 'product_repository_impl.dart';
import 'stock_repository_impl.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepositoryImpl(ref.watch(inventoryDaoProvider));
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    database: ref.watch(appDatabaseProvider),
    productDao: ref.watch(productDaoProvider),
    stockDao: ref.watch(stockDaoProvider),
  );
});

final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return StockRepositoryImpl(ref.watch(stockDaoProvider));
});

final inventoryExportRepositoryProvider = Provider<InventoryExportRepository>((ref) {
  return InventoryExportRepositoryImpl(
    database: ref.watch(appDatabaseProvider),
    productDao: ref.watch(productDaoProvider),
    stockDao: ref.watch(stockDaoProvider),
  );
});
