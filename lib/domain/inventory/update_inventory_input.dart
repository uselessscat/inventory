import 'package:inventory/gen/strings.g.dart';

class UpdateInventoryInput {
  const UpdateInventoryInput._({required this.inventoryId, required this.name, required this.description});

  final int inventoryId;
  final String name;
  final String? description;

  factory UpdateInventoryInput.parse({required int inventoryId, required String name, String? description}) {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw const UpdateInventoryValidationException.nameRequired();
    }

    return UpdateInventoryInput._(
      inventoryId: inventoryId,
      name: normalizedName,
      description: _normalizeOptionalText(description),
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

class UpdateInventoryValidationException implements Exception {
  const UpdateInventoryValidationException.nameRequired();

  String get message => t.validation.updateInventoryNameRequired;

  @override
  String toString() => message;
}
