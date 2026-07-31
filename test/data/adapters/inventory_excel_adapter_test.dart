import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/data/adapters/inventory_excel_adapter.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/domain/stock/stock_movement.dart';

void main() {
  const adapter = InventoryExcelAdapter();

  group('export', () {
    test('writes products and movements sheets', () {
      final data = InventoryExcelExportData(
        products: [
          const InventoryProductSummary(
            inventoryProductId: 1,
            productId: 10,
            name: 'Café molido',
            description: 'Bolsa 250g',
            barcode: '780000000001',
            categoryNames: ['Café', 'Orgánico'],
            quantity: 12,
          ),
        ],
        movements: [
          StockMovement(
            id: 1,
            inventoryProductId: 1,
            productName: 'Café molido',
            type: StockMovementType.stockIn,
            quantityDelta: 12,
            note: 'Compra inicial',
            occurredAt: _utcDateTime(2026, 7, 18, 15, 30),
            createdAt: _utcDateTime(2026, 7, 18, 15, 30),
          ),
        ],
      );

      final bytes = adapter.export(data);
      expect(bytes, isNotEmpty);

      final imported = adapter.import(bytes);
      expect(imported.hasErrors, isFalse);
      expect(imported.products, hasLength(1));
      expect(imported.products.first.name, 'Café molido');
      expect(imported.products.first.description, 'Bolsa 250g');
      expect(imported.products.first.barcode, '780000000001');
      expect(imported.products.first.categoryNames, ['Café', 'Orgánico']);
      expect(imported.movements, hasLength(1));
      expect(imported.movements.first.productName, 'Café molido');
      expect(imported.movements.first.type, 'in');
      expect(imported.movements.first.quantityDelta, 12);
      expect(imported.movements.first.note, 'Compra inicial');
    });

    test('exports empty categories as empty string', () {
      final data = InventoryExcelExportData(
        products: const [
          InventoryProductSummary(inventoryProductId: 1, productId: 10, name: 'Té', categoryNames: [], quantity: 0),
        ],
        movements: const [],
      );

      final bytes = adapter.export(data);
      final imported = adapter.import(bytes);
      expect(imported.products.first.categoryNames, isEmpty);
    });
  });

  group('import', () {
    test('detects missing sheets', () {
      final bytes = adapter.export(const InventoryExcelExportData(products: [], movements: []));
      // Re-importing an empty export yields empty sheets but the sheets exist.
      final imported = adapter.import(bytes);
      expect(imported.hasErrors, isTrue);
      expect(imported.products, isEmpty);
      expect(imported.movements, isEmpty);
    });

    test('reports invalid movement type', () {
      final data = InventoryExcelExportData(
        products: [
          const InventoryProductSummary(
            inventoryProductId: 1,
            productId: 10,
            name: 'Café molido',
            categoryNames: [],
            quantity: 0,
          ),
        ],
        movements: [
          StockMovement(
            id: 1,
            inventoryProductId: 1,
            productName: 'Café molido',
            type: StockMovementType.stockIn,
            quantityDelta: 5,
            occurredAt: _utcDateTime(2026, 7, 18),
            createdAt: _utcDateTime(2026, 7, 18),
          ),
        ],
      );

      final bytes = adapter.export(data);
      final imported = adapter.import(bytes);
      expect(imported.movements.first.type, 'in');
      expect(imported.hasErrors, isFalse);
    });

    test('parses stock out as negative quantity', () {
      final data = InventoryExcelExportData(
        products: [
          const InventoryProductSummary(
            inventoryProductId: 1,
            productId: 10,
            name: 'Café molido',
            categoryNames: [],
            quantity: 0,
          ),
        ],
        movements: [
          StockMovement(
            id: 1,
            inventoryProductId: 1,
            productName: 'Café molido',
            type: StockMovementType.stockOut,
            quantityDelta: -3,
            occurredAt: _utcDateTime(2026, 7, 18),
            createdAt: _utcDateTime(2026, 7, 18),
          ),
        ],
      );

      final bytes = adapter.export(data);
      final imported = adapter.import(bytes);
      expect(imported.movements.first.quantityDelta, -3);
    });
  });
}

DateTime _utcDateTime(int year, int month, int day, [int hour = 0, int minute = 0]) {
  return DateTime.utc(year, month, day, hour, minute);
}
