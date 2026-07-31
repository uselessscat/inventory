import 'package:drift/drift.dart';
import 'package:inventory/data/local/database.dart';
import 'package:inventory/data/local/tables.dart';
import 'package:inventory/domain/inventory/create_inventory_input.dart';
import 'package:inventory/domain/inventory/delete_inventory_input.dart';
import 'package:inventory/domain/inventory/inventory.dart' as domain;
import 'package:inventory/domain/inventory/update_inventory_input.dart';

part 'inventory_dao.g.dart';

@DriftAccessor(tables: [Inventories])
class InventoryDao extends DatabaseAccessor<AppDatabase> with _$InventoryDaoMixin {
  InventoryDao(super.attachedDatabase);

  Future<List<domain.Inventory>> fetchActiveInventories() async {
    final query = select(inventories)
      ..where((table) => table.deletedAt.isNull())
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)]);
    final rows = await query.get();

    return rows.map(_mapInventory).toList(growable: false);
  }

  Future<domain.Inventory?> fetchInventoryById(int inventoryId) async {
    final query = select(inventories)
      ..where((table) => table.id.equals(inventoryId) & table.deletedAt.isNull())
      ..limit(1);
    final row = await query.getSingleOrNull();

    return row == null ? null : _mapInventory(row);
  }

  Future<void> createInventory(CreateInventoryInput input) async {
    final now = DateTime.now().toUtc().toIso8601String();

    await into(
      inventories,
    ).insert(InventoriesCompanion.insert(name: input.name, description: Value(input.description), createdAt: now));
  }

  Future<void> updateInventory(UpdateInventoryInput input) async {
    final statement = update(inventories)
      ..where((table) => table.id.equals(input.inventoryId) & table.deletedAt.isNull());

    await statement.write(InventoriesCompanion(name: Value(input.name), description: Value(input.description)));
  }

  Future<void> deleteInventory(DeleteInventoryInput input) async {
    final statement = update(inventories)
      ..where((table) => table.id.equals(input.inventoryId) & table.deletedAt.isNull());

    await statement.write(InventoriesCompanion(deletedAt: Value(DateTime.now().toUtc().toIso8601String())));
  }

  domain.Inventory _mapInventory(Inventory row) {
    return domain.Inventory(
      id: row.id,
      name: row.name,
      description: row.description,
      createdAt: DateTime.parse(row.createdAt).toLocal(),
      deletedAt: _parseDate(row.deletedAt),
    );
  }

  DateTime? _parseDate(String? value) {
    return value == null ? null : DateTime.parse(value).toLocal();
  }
}
