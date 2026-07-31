import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/data/local/daos/product_dao.dart';
import 'package:inventory/data/local/daos/stock_dao.dart';
import 'package:inventory/data/local/database.dart';
import 'package:inventory/data/repositories/product_repository_impl.dart';
import 'package:inventory/domain/product/create_product_input.dart';
import 'package:inventory/domain/product/delete_product_input.dart';
import 'package:inventory/domain/product/update_product_input.dart';

void main() {
  test('creates product in inventory and lists it with zero quantity', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final stockDao = StockDao(database);
    final repository = ProductRepositoryImpl(database: database, productDao: ProductDao(database), stockDao: stockDao);
    final inventoryId = await _insertInventory(database);

    await repository.createProduct(
      CreateProductInput.parse(
        inventoryId: inventoryId,
        name: 'Café molido',
        barcode: '780000000001',
        categoryNames: ['Café en grano', 'Orgánico'],
      ),
    );

    final products = await stockDao.fetchInventoryProducts(inventoryId: inventoryId);

    expect(products, hasLength(1));
    expect(products.single.name, 'Café molido');
    expect(products.single.barcode, '780000000001');
    expect(products.single.quantity, 0);

    final categories = await database.select(database.categories).get();
    final productCategories = await database.select(database.productCategories).get();
    expect(categories.map((category) => category.name), ['Café en grano', 'Orgánico']);
    expect(productCategories, hasLength(2));

    final product = await repository.fetchProductDetail(products.single.inventoryProductId);
    expect(product?.categoryNames, ['Café en grano', 'Orgánico']);
  });

  test('updates product categories and soft deletes removed associations', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final stockDao = StockDao(database);
    final repository = ProductRepositoryImpl(database: database, productDao: ProductDao(database), stockDao: stockDao);
    final inventoryId = await _insertInventory(database);

    await repository.createProduct(
      CreateProductInput.parse(inventoryId: inventoryId, name: 'Café molido', categoryNames: ['Café', 'Orgánico']),
    );
    final summary = (await stockDao.fetchInventoryProducts(inventoryId: inventoryId)).single;

    await repository.updateProduct(
      UpdateProductInput.parse(
        productId: summary.productId,
        name: 'Café molido',
        categoryNames: ['Orgánico', 'Comercio justo'],
      ),
    );

    final product = await repository.fetchProductDetail(summary.inventoryProductId);
    expect(product?.categoryNames, ['Comercio justo', 'Orgánico']);
    final activeAssociations = await (database.select(
      database.productCategories,
    )..where((row) => row.deletedAt.isNull())).get();
    final deletedAssociations = await (database.select(
      database.productCategories,
    )..where((row) => row.deletedAt.isNotNull())).get();
    expect(activeAssociations, hasLength(2));
    expect(deletedAssociations, hasLength(2));
  });

  test('soft deletes the product association without deleting the global product', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final stockDao = StockDao(database);
    final repository = ProductRepositoryImpl(database: database, productDao: ProductDao(database), stockDao: stockDao);
    final inventoryId = await _insertInventory(database);

    await repository.createProduct(CreateProductInput.parse(inventoryId: inventoryId, name: 'Café molido'));
    final summary = (await stockDao.fetchInventoryProducts(inventoryId: inventoryId)).single;

    await repository.deleteProduct(
      DeleteProductInput.parse(
        inventoryProductId: summary.inventoryProductId,
        productName: summary.name,
        confirmation: summary.name,
      ),
    );

    expect(await stockDao.fetchInventoryProducts(inventoryId: inventoryId), isEmpty);
    expect((await database.select(database.inventoryProducts).getSingle()).deletedAt, isNotNull);
    expect((await database.select(database.products).getSingle()).deletedAt, isNull);
  });

  test('reuses existing categories without case sensitivity', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = ProductRepositoryImpl(
      database: database,
      productDao: ProductDao(database),
      stockDao: StockDao(database),
    );
    final inventoryId = await _insertInventory(database);

    await repository.createProduct(
      CreateProductInput.parse(inventoryId: inventoryId, name: 'Café', categoryNames: ['Orgánico']),
    );
    await repository.createProduct(
      CreateProductInput.parse(inventoryId: inventoryId, name: 'Té', categoryNames: ['orgánico']),
    );

    expect(await database.select(database.categories).get(), hasLength(1));
    expect(await database.select(database.productCategories).get(), hasLength(2));
  });

  test('creates product when barcode and description are empty', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final stockDao = StockDao(database);
    final repository = ProductRepositoryImpl(database: database, productDao: ProductDao(database), stockDao: stockDao);
    final inventoryId = await _insertInventory(database);

    await repository.createProduct(
      CreateProductInput.parse(inventoryId: inventoryId, name: 'Té negro', description: '', barcode: ''),
    );

    final products = await stockDao.fetchInventoryProducts(inventoryId: inventoryId);

    expect(products, hasLength(1));
    expect(products.single.name, 'Té negro');
    expect(products.single.description, isNull);
    expect(products.single.barcode, isNull);
    expect(products.single.quantity, 0);
  });

  test('creates product when only description is present', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final stockDao = StockDao(database);
    final repository = ProductRepositoryImpl(database: database, productDao: ProductDao(database), stockDao: stockDao);
    final inventoryId = await _insertInventory(database);

    await repository.createProduct(
      CreateProductInput.parse(inventoryId: inventoryId, name: 'Azúcar', description: 'Bolsa de 1 kg', barcode: ''),
    );

    final products = await stockDao.fetchInventoryProducts(inventoryId: inventoryId);

    expect(products, hasLength(1));
    expect(products.single.name, 'Azúcar');
    expect(products.single.description, 'Bolsa de 1 kg');
    expect(products.single.barcode, isNull);
  });
}

Future<int> _insertInventory(AppDatabase database) {
  return database.customInsert('''
    INSERT INTO inventories (name, description, created_at, deleted_at)
    VALUES ('Bodega central', NULL, '2026-07-04T10:30:00Z', NULL)
  ''', updates: const {});
}
