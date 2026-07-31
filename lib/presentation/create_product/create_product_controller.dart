import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/product/create_product_input.dart';
import 'package:inventory/presentation/inventory_detail/inventory_detail_controller.dart';

final createProductControllerProvider = AsyncNotifierProvider<CreateProductController, void>(
  CreateProductController.new,
);

class CreateProductController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> create({
    required int inventoryId,
    required String name,
    String? description,
    String? barcode,
    Iterable<String> categoryNames = const [],
  }) async {
    state = const AsyncLoading();

    try {
      final input = CreateProductInput.parse(
        inventoryId: inventoryId,
        name: name,
        description: description,
        barcode: barcode,
        categoryNames: categoryNames,
      );

      await ref.read(productRepositoryProvider).createProduct(input);
      ref.invalidate(inventoryProductsProvider);
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
