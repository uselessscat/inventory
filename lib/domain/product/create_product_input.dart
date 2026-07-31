import 'package:inventory/gen/strings.g.dart';

class CreateProductInput {
  const CreateProductInput._({
    required this.inventoryId,
    required this.name,
    required this.description,
    required this.barcode,
    required this.categoryNames,
  });

  final int inventoryId;
  final String name;
  final String? description;
  final String? barcode;
  final List<String> categoryNames;

  factory CreateProductInput.parse({
    required int inventoryId,
    required String name,
    String? description,
    String? barcode,
    Iterable<String> categoryNames = const [],
  }) {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      throw const CreateProductValidationException.nameRequired();
    }

    return CreateProductInput._(
      inventoryId: inventoryId,
      name: normalizedName,
      description: _normalizeOptionalText(description),
      barcode: _normalizeOptionalText(barcode),
      categoryNames: _normalizeCategoryNames(categoryNames),
    );
  }

  static List<String> _normalizeCategoryNames(Iterable<String> values) {
    final categoryNamesByKey = <String, String>{};

    for (final value in values) {
      final normalized = value.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (normalized.isNotEmpty) {
        categoryNamesByKey.putIfAbsent(normalized.toLowerCase(), () => normalized);
      }
    }

    return List.unmodifiable(categoryNamesByKey.values);
  }

  static String? _normalizeOptionalText(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

class CreateProductValidationException implements Exception {
  const CreateProductValidationException.nameRequired();

  String get message => t.validation.createProductNameRequired;

  @override
  String toString() => message;
}
