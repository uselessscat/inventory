import 'package:drift/drift.dart';
import 'package:inventory/data/local/database.dart';
import 'package:inventory/data/local/tables.dart';
import 'package:inventory/domain/stock/create_stock_movement_input.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/domain/stock/stock_movement.dart' as domain;

part 'stock_dao.g.dart';

@DriftAccessor(tables: [Categories, Products, ProductCategories, InventoryProducts, StockMovements])
class StockDao extends DatabaseAccessor<AppDatabase> with _$StockDaoMixin {
  StockDao(super.attachedDatabase);

  Future<List<InventoryProductSummary>> fetchInventoryProducts({required int inventoryId, String search = ''}) async {
    final quantity = stockMovements.quantityDelta.sum();
    final query =
        select(inventoryProducts).join([
            innerJoin(products, products.id.equalsExp(inventoryProducts.productId)),
            leftOuterJoin(
              stockMovements,
              stockMovements.inventoryProductId.equalsExp(inventoryProducts.id) & stockMovements.deletedAt.isNull(),
            ),
          ])
          ..addColumns([quantity])
          ..where(
            inventoryProducts.inventoryId.equals(inventoryId) &
                inventoryProducts.deletedAt.isNull() &
                products.deletedAt.isNull(),
          )
          ..groupBy([inventoryProducts.id, products.id, products.name, products.description, products.barcode])
          ..orderBy([OrderingTerm.asc(products.name.lower())]);

    final normalizedSearch = search.trim().toLowerCase();
    if (normalizedSearch.isNotEmpty) {
      final pattern = '%$normalizedSearch%';
      query.where(products.name.lower().like(pattern) | products.barcode.lower().like(pattern));
    }

    final rows = await query.get();
    if (rows.isEmpty) {
      return const [];
    }

    final productIds = rows.map((row) => row.readTable(products).id).toSet();
    final categoriesQuery =
        select(categories).join([innerJoin(productCategories, productCategories.categoryId.equalsExp(categories.id))])
          ..where(
            productCategories.productId.isIn(productIds) &
                productCategories.deletedAt.isNull() &
                categories.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.asc(categories.name.lower())]);
    final categoryRows = await categoriesQuery.get();
    final categoryNamesByProductId = <int, List<String>>{};
    for (final row in categoryRows) {
      final productCategory = row.readTable(productCategories);
      final category = row.readTable(categories);
      categoryNamesByProductId.putIfAbsent(productCategory.productId, () => []).add(category.name);
    }

    return rows
        .map((row) {
          final inventoryProduct = row.readTable(inventoryProducts);
          final product = row.readTable(products);
          return InventoryProductSummary(
            inventoryProductId: inventoryProduct.id,
            productId: product.id,
            name: product.name,
            description: product.description,
            barcode: product.barcode,
            categoryNames: categoryNamesByProductId[product.id] ?? const [],
            quantity: row.read(quantity) ?? 0,
          );
        })
        .toList(growable: false);
  }

  Future<List<domain.StockMovement>> fetchStockMovements({required int inventoryId, int? inventoryProductId}) async {
    final query =
        select(stockMovements).join([
            innerJoin(inventoryProducts, inventoryProducts.id.equalsExp(stockMovements.inventoryProductId)),
            innerJoin(products, products.id.equalsExp(inventoryProducts.productId)),
          ])
          ..where(
            inventoryProducts.inventoryId.equals(inventoryId) &
                stockMovements.deletedAt.isNull() &
                inventoryProducts.deletedAt.isNull() &
                products.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(stockMovements.occurredAt), OrderingTerm.desc(stockMovements.id)]);

    if (inventoryProductId != null) {
      query.where(stockMovements.inventoryProductId.equals(inventoryProductId));
    }

    final rows = await query.get();
    return rows
        .map((row) {
          final movement = row.readTable(stockMovements);
          final product = row.readTable(products);
          return domain.StockMovement(
            id: movement.id,
            inventoryProductId: movement.inventoryProductId,
            productName: product.name,
            type: _parseMovementType(movement.type),
            quantityDelta: movement.quantityDelta,
            note: movement.note,
            occurredAt: DateTime.parse(movement.occurredAt).toLocal(),
            createdAt: DateTime.parse(movement.createdAt).toLocal(),
          );
        })
        .toList(growable: false);
  }

  Future<void> attachProductToInventory({
    required int inventoryId,
    required int productId,
    required String createdAt,
  }) async {
    await into(
      inventoryProducts,
    ).insert(InventoryProductsCompanion.insert(inventoryId: inventoryId, productId: productId, createdAt: createdAt));
  }

  Future<void> createStockMovement(CreateStockMovementInput input) async {
    final now = DateTime.now().toUtc().toIso8601String();

    await into(stockMovements).insert(
      StockMovementsCompanion.insert(
        inventoryProductId: input.inventoryProductId,
        type: input.type.value,
        quantityDelta: input.quantityDelta,
        note: Value(input.note),
        occurredAt: now,
        createdAt: now,
      ),
    );
  }

  domain.StockMovementType _parseMovementType(String value) {
    return domain.StockMovementType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => domain.StockMovementType.adjustment,
    );
  }
}
