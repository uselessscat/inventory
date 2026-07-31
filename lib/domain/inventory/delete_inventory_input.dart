import 'package:inventory/gen/strings.g.dart';

class DeleteInventoryInput {
  const DeleteInventoryInput._({required this.inventoryId});

  final int inventoryId;

  factory DeleteInventoryInput.parse({
    required int inventoryId,
    required String inventoryName,
    required String confirmation,
  }) {
    if (confirmation.trim() != inventoryName) {
      throw const DeleteInventoryValidationException.nameMismatch();
    }

    return DeleteInventoryInput._(inventoryId: inventoryId);
  }
}

class DeleteInventoryValidationException implements Exception {
  const DeleteInventoryValidationException.nameMismatch();

  String get message => t.validation.deleteInventoryNameMismatch;

  @override
  String toString() => message;
}
