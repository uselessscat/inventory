import 'package:inventory/gen/strings.g.dart';

class CreateInventoryInput {
  const CreateInventoryInput._({required this.name, required this.description});

  final String name;
  final String? description;

  factory CreateInventoryInput.parse({required String name, String? description}) {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      throw const CreateInventoryValidationException.nameRequired();
    }

    return CreateInventoryInput._(name: normalizedName, description: _normalizeDescription(description));
  }

  static String? _normalizeDescription(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

class CreateInventoryValidationException implements Exception {
  const CreateInventoryValidationException.nameRequired();

  String get message => t.validation.createInventoryNameRequired;

  @override
  String toString() => message;
}
