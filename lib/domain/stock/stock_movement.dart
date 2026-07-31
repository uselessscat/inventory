enum StockMovementType {
  stockIn('in'),
  stockOut('out'),
  adjustment('adjustment');

  const StockMovementType(this.value);

  final String value;
}

class StockMovement {
  const StockMovement({
    required this.id,
    required this.inventoryProductId,
    required this.productName,
    required this.type,
    required this.quantityDelta,
    required this.occurredAt,
    required this.createdAt,
    this.note,
  });

  final int id;
  final int inventoryProductId;
  final String productName;
  final StockMovementType type;
  final double quantityDelta;
  final String? note;
  final DateTime occurredAt;
  final DateTime createdAt;
}
