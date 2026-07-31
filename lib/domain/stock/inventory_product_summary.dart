class InventoryProductSummary {
  const InventoryProductSummary({
    required this.inventoryProductId,
    required this.productId,
    required this.name,
    required this.quantity,
    this.description,
    this.barcode,
    this.categoryNames = const [],
  });

  final int inventoryProductId;
  final int productId;
  final String name;
  final String? description;
  final String? barcode;
  final List<String> categoryNames;
  final double quantity;
}
