import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/data/adapters/inventory_excel_adapter.dart';
import 'package:inventory/data/local/daos/inventory_dao.dart';
import 'package:inventory/data/local/daos/product_dao.dart';
import 'package:inventory/data/local/daos/stock_dao.dart';
import 'package:inventory/data/local/database.dart' hide StockMovement;
import 'package:inventory/data/repositories/inventory_export_repository_impl.dart';
import 'package:inventory/domain/inventory/create_inventory_input.dart';
import 'package:inventory/domain/inventory/inventory_export_repository.dart';
import 'package:inventory/domain/product/create_product_input.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/domain/stock/stock_movement.dart';

void main() {
  late AppDatabase database;
  late InventoryExportRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = InventoryExportRepositoryImpl(
      database: database,
      productDao: ProductDao(database),
      stockDao: StockDao(database),
    );
  });

  tearDown(() => database.close());

  Future<int> createInventory() async {
    final dao = InventoryDao(database);
    await dao.createInventory(CreateInventoryInput.parse(name: 'Bodega Central'));
    final inventories = await dao.fetchActiveInventories();
    return inventories.single.id;
  }

  group('exportInventory', () {
    test('exports empty inventory', () async {
      final inventoryId = await createInventory();
      final result = await repository.exportInventory(inventoryId: inventoryId, targetPath: '/tmp/export_test.xlsx');

      expect(result.logs, contains('0 productos encontrados.'));
      expect(result.logs, contains('0 movimientos encontrados.'));
      expect(result.logs, contains('Archivo generado.'));
    });

    test('exports products and movements', () async {
      final inventoryId = await createInventory();
      final productId = await ProductDao(
        database,
      ).createProduct(_createProductInput(name: 'Café'), DateTime.now().toUtc().toIso8601String());
      await StockDao(database).attachProductToInventory(
        inventoryId: inventoryId,
        productId: productId,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      );

      final result = await repository.exportInventory(inventoryId: inventoryId, targetPath: '/tmp/export_test.xlsx');

      expect(result.logs, contains('1 productos encontrados.'));
      expect(result.logs, contains('0 movimientos encontrados.'));
    });
  });

  group('importInventory', () {
    test('imports products and matches by name', () async {
      final inventoryId = await createInventory();
      final bytes = const InventoryExcelAdapter().export(
        InventoryExcelExportData(
          products: const [
            InventoryProductSummary(
              inventoryProductId: 1,
              productId: 1,
              name: 'Café',
              description: 'Bolsa 250g',
              barcode: '123',
              categoryNames: ['Bebidas'],
              quantity: 0,
            ),
          ],
          movements: const [],
        ),
      );

      final result = await repository.importInventory(inventoryId: inventoryId, bytes: bytes);

      expect(result.logs, contains('Producto procesado: Café'));

      final products = await StockDao(database).fetchInventoryProducts(inventoryId: inventoryId);
      expect(products, hasLength(1));
      expect(products.first.name, 'Café');
      expect(products.first.barcode, '123');
      expect(products.first.categoryNames, ['Bebidas']);
    });

    test('updates existing product by name', () async {
      final inventoryId = await createInventory();
      final now = DateTime.now().toUtc().toIso8601String();
      final productId = await ProductDao(
        database,
      ).createProduct(_createProductInput(name: 'Café', barcode: 'old'), now);
      await StockDao(database).attachProductToInventory(inventoryId: inventoryId, productId: productId, createdAt: now);

      final bytes = const InventoryExcelAdapter().export(
        InventoryExcelExportData(
          products: const [
            InventoryProductSummary(
              inventoryProductId: 1,
              productId: 1,
              name: 'Café',
              barcode: 'new',
              categoryNames: [],
              quantity: 0,
            ),
          ],
          movements: const [],
        ),
      );

      await repository.importInventory(inventoryId: inventoryId, bytes: bytes);

      final products = await StockDao(database).fetchInventoryProducts(inventoryId: inventoryId);
      expect(products.first.barcode, 'new');
    });

    test('imports movements attached to matched products', () async {
      final inventoryId = await createInventory();
      final bytes = const InventoryExcelAdapter().export(
        InventoryExcelExportData(
          products: const [
            InventoryProductSummary(inventoryProductId: 1, productId: 1, name: 'Café', categoryNames: [], quantity: 0),
          ],
          movements: [
            StockMovement(
              id: 1,
              inventoryProductId: 1,
              productName: 'Café',
              type: StockMovementType.stockIn,
              quantityDelta: 10,
              occurredAt: _utcDateTime(2026, 7, 18),
              createdAt: _utcDateTime(2026, 7, 18),
            ),
          ],
        ),
      );

      final result = await repository.importInventory(inventoryId: inventoryId, bytes: bytes);

      expect(result.logs, contains('1 movimientos importados.'));

      final products = await StockDao(database).fetchInventoryProducts(inventoryId: inventoryId);
      expect(products.first.quantity, 10);
    });
  });
}

CreateProductInput _createProductInput({required String name, String? barcode}) {
  return CreateProductInput.parse(inventoryId: 1, name: name, barcode: barcode, categoryNames: const []);
}

DateTime _utcDateTime(int year, int month, int day) {
  return DateTime.utc(year, month, day);
}
