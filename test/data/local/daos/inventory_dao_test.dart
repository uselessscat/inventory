import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/data/local/daos/inventory_dao.dart';
import 'package:inventory/data/local/database.dart';
import 'package:inventory/domain/inventory/create_inventory_input.dart';
import 'package:inventory/domain/inventory/delete_inventory_input.dart';
import 'package:inventory/domain/inventory/update_inventory_input.dart';

void main() {
  test('creates inventory when description is empty', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final dao = InventoryDao(database);

    await dao.createInventory(CreateInventoryInput.parse(name: 'Bodega central', description: ''));

    final inventories = await dao.fetchActiveInventories();

    expect(inventories, hasLength(1));
    expect(inventories.single.name, 'Bodega central');
    expect(inventories.single.description, isNull);
  });

  test('updates inventory details', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final dao = InventoryDao(database);

    await dao.createInventory(CreateInventoryInput.parse(name: 'Bodega central'));
    final inventory = (await dao.fetchActiveInventories()).single;

    await dao.updateInventory(
      UpdateInventoryInput.parse(
        inventoryId: inventory.id,
        name: 'Bodega norte',
        description: 'Productos refrigerados',
      ),
    );

    final updated = await dao.fetchInventoryById(inventory.id);
    expect(updated?.name, 'Bodega norte');
    expect(updated?.description, 'Productos refrigerados');
  });

  test('marks inventory as deleted without removing its row', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final dao = InventoryDao(database);

    await dao.createInventory(CreateInventoryInput.parse(name: 'Bodega central'));
    final inventory = (await dao.fetchActiveInventories()).single;

    await dao.deleteInventory(
      DeleteInventoryInput.parse(
        inventoryId: inventory.id,
        inventoryName: inventory.name,
        confirmation: inventory.name,
      ),
    );

    expect(await dao.fetchActiveInventories(), isEmpty);
    expect(await dao.fetchInventoryById(inventory.id), isNull);

    final row = await database
        .customSelect('SELECT deleted_at FROM inventories WHERE rowid = ?', variables: [Variable<int>(inventory.id)])
        .getSingle();
    expect(row.readNullable<String>('deleted_at'), isNotNull);
  });
}
