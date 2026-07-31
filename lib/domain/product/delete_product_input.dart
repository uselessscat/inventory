import 'package:inventory/gen/strings.g.dart';

class DeleteProductInput {
  const DeleteProductInput._({required this.inventoryProductId});

  final int inventoryProductId;

  factory DeleteProductInput.parse({
    required int inventoryProductId,
    required String productName,
    required String confirmation,
  }) {
    if (confirmation.trim() != productName) {
      throw const DeleteProductValidationException.nameMismatch();
    }

    return DeleteProductInput._(inventoryProductId: inventoryProductId);
  }
}

class DeleteProductValidationException implements Exception {
  const DeleteProductValidationException.nameMismatch();

  String get message => t.validation.deleteProductNameMismatch;

  @override
  String toString() => message;
}
