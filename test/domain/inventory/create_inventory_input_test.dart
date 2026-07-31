import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/domain/inventory/create_inventory_input.dart';

void main() {
  test('normalizes create inventory input', () {
    final input = CreateInventoryInput.parse(name: '  Bodega central  ', description: '  ');

    expect(input.name, 'Bodega central');
    expect(input.description, isNull);
  });

  test('rejects empty inventory name', () {
    expect(() => CreateInventoryInput.parse(name: '  '), throwsA(isA<CreateInventoryValidationException>()));
  });
}
