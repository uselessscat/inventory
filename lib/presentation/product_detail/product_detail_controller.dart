import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/product/product_detail.dart';
import 'package:inventory/domain/product/update_product_input.dart';
import 'package:inventory/presentation/inventory_detail/inventory_detail_controller.dart';

final productDetailProvider = FutureProvider.family<ProductDetail?, int>((ref, inventoryProductId) {
  return ref.watch(productRepositoryProvider).fetchProductDetail(inventoryProductId);
});

final updateProductControllerProvider = AsyncNotifierProvider<UpdateProductController, void>(
  UpdateProductController.new,
);

class UpdateProductController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> save({
    required int inventoryId,
    required int inventoryProductId,
    required int productId,
    required String name,
    String? description,
    String? barcode,
    Iterable<String> categoryNames = const [],
  }) async {
    state = const AsyncLoading();

    try {
      final input = UpdateProductInput.parse(
        productId: productId,
        name: name,
        description: description,
        barcode: barcode,
        categoryNames: categoryNames,
      );

      await ref.read(productRepositoryProvider).updateProduct(input);
      ref.invalidate(productDetailProvider(inventoryProductId));
      ref.invalidate(inventoryProductsProvider(InventoryProductsQuery(inventoryId: inventoryId)));
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
