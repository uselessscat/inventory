import 'package:drift/drift.dart';

class Inventories extends Table {
  late final id = integer().autoIncrement()();
  late final name = text()();
  late final description = text().nullable()();
  late final createdAt = text().named('created_at')();
  late final deletedAt = text().named('deleted_at').nullable()();
}

class Categories extends Table {
  late final id = integer().autoIncrement()();
  late final name = text()();
  late final createdAt = text().named('created_at')();
  late final deletedAt = text().named('deleted_at').nullable()();
}

class Products extends Table {
  late final id = integer().autoIncrement()();
  late final name = text()();
  late final description = text().nullable()();
  late final barcode = text().nullable()();
  late final createdAt = text().named('created_at')();
  late final deletedAt = text().named('deleted_at').nullable()();
}

class ProductCategories extends Table {
  late final id = integer().autoIncrement()();
  late final productId = integer().named('product_id').references(Products, #id)();
  late final categoryId = integer().named('category_id').references(Categories, #id)();
  late final createdAt = text().named('created_at')();
  late final deletedAt = text().named('deleted_at').nullable()();
}

class InventoryProducts extends Table {
  late final id = integer().autoIncrement()();
  late final inventoryId = integer().named('inventory_id')();
  late final productId = integer().named('product_id').references(Products, #id)();
  late final createdAt = text().named('created_at')();
  late final deletedAt = text().named('deleted_at').nullable()();
}

class StockMovements extends Table {
  late final id = integer().autoIncrement()();
  late final inventoryProductId = integer().named('inventory_product_id').references(InventoryProducts, #id)();
  late final type = text().customConstraint("NOT NULL CHECK (type IN ('in', 'out', 'adjustment'))")();
  late final quantityDelta = real().named('quantity_delta')();
  late final note = text().nullable()();
  late final occurredAt = text().named('occurred_at')();
  late final createdAt = text().named('created_at')();
  late final deletedAt = text().named('deleted_at').nullable()();
}
