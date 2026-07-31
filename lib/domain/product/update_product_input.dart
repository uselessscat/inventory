import 'package:inventory/gen/strings.g.dart';

class UpdateProductInput {
  const UpdateProductInput._({
    required this.productId,
    required this.name,
    required this.description,
    required this.barcode,
    required this.categoryNames,
  });

  final int productId;
  final String name;
  final String? description;
  final String? barcode;
  final List<String> categoryNames;

  factory UpdateProductInput.parse({
    required int productId,
    required String name,
    String? description,
    String? barcode,
    Iterable<String> categoryNames = const [],
  }) {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw const UpdateProductValidationException.nameRequired();
    }

    return UpdateProductInput._(
      productId: productId,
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

class UpdateProductValidationException implements Exception {
  const UpdateProductValidationException.nameRequired();

  String get message => t.validation.updateProductNameRequired;

  @override
  String toString() => message;
}
