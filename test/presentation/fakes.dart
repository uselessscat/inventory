import 'package:inventory/domain/inventory/create_inventory_input.dart';
import 'package:inventory/domain/inventory/delete_inventory_input.dart';
import 'package:inventory/domain/inventory/inventory.dart';
import 'package:inventory/domain/inventory/inventory_repository.dart';
import 'package:inventory/domain/inventory/update_inventory_input.dart';
import 'package:inventory/domain/stock/create_stock_movement_input.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/domain/stock/stock_repository.dart';

class FakeInventoryRepository implements InventoryRepository {
  @override
  Future<void> createInventory(CreateInventoryInput input) async {}

  @override
  Future<List<Inventory>> fetchActiveInventories() {
    return Future.value(const []);
  }

  @override
  Future<Inventory?> fetchInventoryById(int inventoryId) {
    return Future.value(
      Inventory(id: inventoryId, name: 'Bodega Central', description: null, createdAt: DateTime(2026, 7, 4, 10, 30)),
    );
  }

  @override
  Future<void> updateInventory(UpdateInventoryInput input) async {}

  @override
  Future<void> deleteInventory(DeleteInventoryInput input) async {}
}

class FakeStockRepository implements StockRepository {
  const FakeStockRepository({this.products = const [], this.movements = const []});

  final List<InventoryProductSummary> products;
  final List<StockMovement> movements;

  @override
  Future<void> createStockMovement(CreateStockMovementInput input) async {}

  @override
  Future<List<InventoryProductSummary>> fetchInventoryProducts({required int inventoryId, String search = ''}) {
    return Future.value(products);
  }

  @override
  Future<List<StockMovement>> fetchStockMovements({required int inventoryId, int? inventoryProductId}) {
    return Future.value(movements);
  }
}
