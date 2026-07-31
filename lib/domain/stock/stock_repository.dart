import 'package:inventory/domain/stock/create_stock_movement_input.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/domain/stock/stock_movement.dart';

abstract class StockRepository {
  Future<List<InventoryProductSummary>> fetchInventoryProducts({required int inventoryId, String search});

  Future<List<StockMovement>> fetchStockMovements({required int inventoryId, int? inventoryProductId});

  Future<void> createStockMovement(CreateStockMovementInput input);
}
