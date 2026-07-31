import 'package:inventory/data/local/daos/stock_dao.dart';
import 'package:inventory/domain/stock/create_stock_movement_input.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/domain/stock/stock_repository.dart';

class StockRepositoryImpl implements StockRepository {
  const StockRepositoryImpl(this._stockDao);

  final StockDao _stockDao;

  @override
  Future<List<InventoryProductSummary>> fetchInventoryProducts({required int inventoryId, String search = ''}) {
    return _stockDao.fetchInventoryProducts(inventoryId: inventoryId, search: search);
  }

  @override
  Future<List<StockMovement>> fetchStockMovements({required int inventoryId, int? inventoryProductId}) {
    return _stockDao.fetchStockMovements(inventoryId: inventoryId, inventoryProductId: inventoryProductId);
  }

  @override
  Future<void> createStockMovement(CreateStockMovementInput input) {
    return _stockDao.createStockMovement(input);
  }
}
