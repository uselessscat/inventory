import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/domain/product/delete_product_input.dart';

void main() {
  test('accepts an exact product name confirmation', () {
    final input = DeleteProductInput.parse(
      inventoryProductId: 7,
      productName: 'Café molido',
      confirmation: 'Café molido',
    );

    expect(input.inventoryProductId, 7);
  });

  test('rejects a different product name confirmation', () {
    expect(
      () => DeleteProductInput.parse(inventoryProductId: 7, productName: 'Café molido', confirmation: 'Café'),
      throwsA(isA<DeleteProductValidationException>()),
    );
  });
}
