import 'dart:io';

import 'package:inventory/data/adapters/inventory_excel_adapter.dart';
import 'package:inventory/data/local/daos/product_dao.dart';
import 'package:inventory/data/local/daos/stock_dao.dart';
import 'package:inventory/data/local/database.dart';
import 'package:inventory/domain/inventory/inventory_export_repository.dart';
import 'package:inventory/domain/stock/create_stock_movement_input.dart';
import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/gen/strings.g.dart';

class InventoryExportRepositoryImpl implements InventoryExportRepository {
  InventoryExportRepositoryImpl({
    required this.database,
    required this.productDao,
    required this.stockDao,
    this.adapter = const InventoryExcelAdapter(),
  });

  final AppDatabase database;
  final ProductDao productDao;
  final StockDao stockDao;
  final InventoryExcelAdapter adapter;

  @override
  Future<ImportExportResult> exportInventory({required int inventoryId, required String targetPath}) async {
    final logs = <String>[];
    final strings = t.inventory.importExport;

    final products = await stockDao.fetchInventoryProducts(inventoryId: inventoryId);
    logs.add(strings.productsFound(count: products.length));

    final movements = await stockDao.fetchStockMovements(inventoryId: inventoryId);
    logs.add(strings.movementsFound(count: movements.length));

    final bytes = adapter.export(InventoryExcelExportData(products: products, movements: movements));

    final file = File(targetPath);
    await file.create(recursive: true);
    await file.writeAsBytes(bytes);

    logs.add(strings.exportFileReady);

    return ImportExportResult(logs: logs);
  }

  @override
  Future<ImportExportResult> importInventory({required int inventoryId, required List<int> bytes}) async {
    final parseResult = adapter.import(bytes);

    if (parseResult.hasErrors && parseResult.products.isEmpty && parseResult.movements.isEmpty) {
      return ImportExportResult(logs: parseResult.logs);
    }

    final logs = <String>[...parseResult.logs];
    final strings = t.inventory.importExport;
    final importedInventoryProductIds = <int>{};

    await database.transaction(() async {
      final now = DateTime.now().toUtc().toIso8601String();
      final productNameToInventoryProductId = <String, int>{};

      for (final importedProduct in parseResult.products) {
        final productId = await productDao.updateOrCreateProduct(
          name: importedProduct.name,
          description: importedProduct.description,
          barcode: importedProduct.barcode,
          createdAt: now,
        );

        await productDao.softDeleteProductCategories(productId: productId, deletedAt: now);
        for (final categoryName in importedProduct.categoryNames) {
          final categoryId = await productDao.findOrCreateCategory(name: categoryName, createdAt: now);
          await productDao.attachCategoryToProduct(productId: productId, categoryId: categoryId, createdAt: now);
        }

        final inventoryProductId = await productDao.findOrAttachInventoryProduct(
          inventoryId: inventoryId,
          productId: productId,
          createdAt: now,
        );
        importedInventoryProductIds.add(inventoryProductId);
        productNameToInventoryProductId[_normalizeName(importedProduct.name)] = inventoryProductId;
        logs.add(strings.productProcessed(name: importedProduct.name));
      }

      var skippedMovements = 0;
      var importedMovements = 0;
      for (final importedMovement in parseResult.movements) {
        final normalizedName = _normalizeName(importedMovement.productName);
        final inventoryProductId = productNameToInventoryProductId[normalizedName];

        if (inventoryProductId == null) {
          logs.add(strings.movementProductNotFound(row: importedMovement.rowIndex, name: importedMovement.productName));
          skippedMovements++;
          continue;
        }

        final type = StockMovementType.values.firstWhere(
          (t) => t.value == importedMovement.type,
          orElse: () => StockMovementType.adjustment,
        );

        await stockDao.createStockMovement(
          CreateStockMovementInput.fromSignedDelta(
            inventoryProductId: inventoryProductId,
            type: type,
            quantityDelta: importedMovement.quantityDelta,
            note: importedMovement.note,
          ),
        );
        importedMovements++;
      }

      if (importedMovements > 0) {
        logs.add(strings.movementsImported(count: importedMovements));
      }
      if (skippedMovements > 0) {
        logs.add(strings.movementsSkipped(count: skippedMovements));
      }
    });

    return ImportExportResult(logs: logs);
  }

  String _normalizeName(String name) => name.trim().toLowerCase();
}
