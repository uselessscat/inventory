import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/domain/stock/create_stock_movement_input.dart';
import 'package:inventory/domain/stock/stock_movement.dart';

void main() {
  test('keeps positive quantity for stock in', () {
    final input = CreateStockMovementInput.parse(
      inventoryProductId: 1,
      type: StockMovementType.stockIn,
      quantity: '10',
    );

    expect(input.quantityDelta, 10);
  });

  test('converts stock out quantity to negative delta', () {
    final input = CreateStockMovementInput.parse(
      inventoryProductId: 1,
      type: StockMovementType.stockOut,
      quantity: '10',
    );

    expect(input.quantityDelta, -10);
  });

  test('allows negative adjustment quantity', () {
    final input = CreateStockMovementInput.parse(
      inventoryProductId: 1,
      type: StockMovementType.adjustment,
      quantity: '-10',
    );

    expect(input.quantityDelta, -10);
  });

  test('rejects negative stock in quantity', () {
    expect(
      () => CreateStockMovementInput.parse(inventoryProductId: 1, type: StockMovementType.stockIn, quantity: '-10'),
      throwsA(isA<CreateStockMovementValidationException>()),
    );
  });
}
