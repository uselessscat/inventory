import 'package:inventory/data/local/daos/inventory_dao.dart';
import 'package:inventory/domain/inventory/create_inventory_input.dart';
import 'package:inventory/domain/inventory/delete_inventory_input.dart';
import 'package:inventory/domain/inventory/inventory.dart';
import 'package:inventory/domain/inventory/inventory_repository.dart';
import 'package:inventory/domain/inventory/update_inventory_input.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  const InventoryRepositoryImpl(this._inventoryDao);

  final InventoryDao _inventoryDao;

  @override
  Future<List<Inventory>> fetchActiveInventories() {
    return _inventoryDao.fetchActiveInventories();
  }

  @override
  Future<Inventory?> fetchInventoryById(int inventoryId) {
    return _inventoryDao.fetchInventoryById(inventoryId);
  }

  @override
  Future<void> createInventory(CreateInventoryInput input) {
    return _inventoryDao.createInventory(input);
  }

  @override
  Future<void> updateInventory(UpdateInventoryInput input) {
    return _inventoryDao.updateInventory(input);
  }

  @override
  Future<void> deleteInventory(DeleteInventoryInput input) {
    return _inventoryDao.deleteInventory(input);
  }
}
