import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/domain/inventory/delete_inventory_input.dart';

void main() {
  test('accepts an exact inventory name confirmation', () {
    final input = DeleteInventoryInput.parse(
      inventoryId: 7,
      inventoryName: 'Bodega Central',
      confirmation: 'Bodega Central',
    );

    expect(input.inventoryId, 7);
  });

  test('rejects a different inventory name confirmation', () {
    expect(
      () => DeleteInventoryInput.parse(inventoryId: 7, inventoryName: 'Bodega Central', confirmation: 'Bodega central'),
      throwsA(isA<DeleteInventoryValidationException>()),
    );
  });
}
