import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/data/local/daos/product_dao.dart';
import 'package:inventory/data/local/daos/stock_dao.dart';
import 'package:inventory/data/local/database.dart';
import 'package:inventory/data/repositories/product_repository_impl.dart';
import 'package:inventory/domain/product/create_product_input.dart';

void main() {
  test('lists product quantity from stock movements', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final stockDao = StockDao(database);
    final repository = ProductRepositoryImpl(database: database, productDao: ProductDao(database), stockDao: stockDao);
    final inventoryId = await _insertInventory(database);

    await repository.createProduct(
      CreateProductInput.parse(
        inventoryId: inventoryId,
        name: 'Arroz',
        barcode: '780000000002',
        categoryNames: ['Granos y cereales', 'Despensa'],
      ),
    );

    final createdProducts = await stockDao.fetchInventoryProducts(inventoryId: inventoryId);
    await database.customInsert(
      '''
      INSERT INTO stock_movements (
        inventory_product_id,
        type,
        quantity_delta,
        note,
        occurred_at,
        created_at,
        deleted_at
      )
      VALUES (?, 'in', 5, NULL, '2026-07-04T10:30:00Z', '2026-07-04T10:30:00Z', NULL)
      ''',
      variables: [drift.Variable<int>(createdProducts.single.inventoryProductId)],
      updates: const {},
    );

    final products = await stockDao.fetchInventoryProducts(inventoryId: inventoryId);

    expect(products.single.quantity, 5);
    expect(products.single.categoryNames, ['Despensa', 'Granos y cereales']);
  });
}

Future<int> _insertInventory(AppDatabase database) {
  return database.customInsert('''
    INSERT INTO inventories (name, description, created_at, deleted_at)
    VALUES ('Bodega central', NULL, '2026-07-04T10:30:00Z', NULL)
  ''', updates: const {});
}
