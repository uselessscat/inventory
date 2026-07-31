import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/data/local/database.dart';

void main() {
  test('creates the schema from declarative Drift tables', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name")
        .map((row) => row.read<String>('name'))
        .get();

    expect(tables, [
      'categories',
      'inventories',
      'inventory_products',
      'product_categories',
      'products',
      'stock_movements',
    ]);
  });
}
