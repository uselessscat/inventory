import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/domain/product/create_product_input.dart';

void main() {
  test('normalizes create product input', () {
    final input = CreateProductInput.parse(
      inventoryId: 1,
      name: '  Café molido  ',
      description: '  ',
      barcode: '  780000000001  ',
      categoryNames: ['  Café en   grano ', 'Orgánico', 'café EN grano', '  '],
    );

    expect(input.inventoryId, 1);
    expect(input.name, 'Café molido');
    expect(input.description, isNull);
    expect(input.barcode, '780000000001');
    expect(input.categoryNames, ['Café en grano', 'Orgánico']);
  });

  test('rejects empty product name', () {
    expect(
      () => CreateProductInput.parse(inventoryId: 1, name: '  '),
      throwsA(isA<CreateProductValidationException>()),
    );
  });
}
