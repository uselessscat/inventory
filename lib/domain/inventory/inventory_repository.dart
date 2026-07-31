import 'package:inventory/domain/inventory/create_inventory_input.dart';
import 'package:inventory/domain/inventory/delete_inventory_input.dart';
import 'package:inventory/domain/inventory/inventory.dart';
import 'package:inventory/domain/inventory/update_inventory_input.dart';

abstract class InventoryRepository {
  Future<List<Inventory>> fetchActiveInventories();

  Future<Inventory?> fetchInventoryById(int inventoryId);

  Future<void> createInventory(CreateInventoryInput input);

  Future<void> updateInventory(UpdateInventoryInput input);

  Future<void> deleteInventory(DeleteInventoryInput input);
}
