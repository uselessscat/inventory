import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/gen/strings.g.dart';

class CreateStockMovementInput {
  const CreateStockMovementInput._({
    required this.inventoryProductId,
    required this.type,
    required this.quantityDelta,
    required this.note,
  });

  final int inventoryProductId;
  final StockMovementType type;
  final double quantityDelta;
  final String? note;

  factory CreateStockMovementInput.parse({
    required int inventoryProductId,
    required StockMovementType type,
    required String quantity,
    String? note,
  }) {
    final parsedQuantity = double.tryParse(quantity.trim().replaceAll(',', '.'));
    if (parsedQuantity == null || parsedQuantity == 0 || (type != StockMovementType.adjustment && parsedQuantity < 0)) {
      throw const CreateStockMovementValidationException.quantityRequired();
    }

    final signedQuantity = switch (type) {
      StockMovementType.stockIn => parsedQuantity,
      StockMovementType.stockOut => -parsedQuantity,
      StockMovementType.adjustment => parsedQuantity,
    };

    return CreateStockMovementInput._(
      inventoryProductId: inventoryProductId,
      type: type,
      quantityDelta: signedQuantity,
      note: _normalizeOptionalText(note),
    );
  }

  factory CreateStockMovementInput.fromSignedDelta({
    required int inventoryProductId,
    required StockMovementType type,
    required double quantityDelta,
    String? note,
  }) {
    if (quantityDelta == 0) {
      throw const CreateStockMovementValidationException.quantityRequired();
    }
    if (type == StockMovementType.stockIn && quantityDelta < 0) {
      throw const CreateStockMovementValidationException.quantityRequired();
    }
    if (type == StockMovementType.stockOut && quantityDelta > 0) {
      throw const CreateStockMovementValidationException.quantityRequired();
    }

    return CreateStockMovementInput._(
      inventoryProductId: inventoryProductId,
      type: type,
      quantityDelta: quantityDelta,
      note: _normalizeOptionalText(note),
    );
  }

  static String? _normalizeOptionalText(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

class CreateStockMovementValidationException implements Exception {
  const CreateStockMovementValidationException.quantityRequired();

  String get message => t.validation.stockMovementQuantityRequired;

  @override
  String toString() => message;
}
