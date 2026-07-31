import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/product/delete_product_input.dart';
import 'package:inventory/presentation/inventory_detail/inventory_detail_controller.dart';
import 'package:inventory/presentation/product_detail/product_detail_controller.dart';
import 'package:inventory/presentation/stock_movement/stock_movement_controller.dart';

final deleteProductControllerProvider = AsyncNotifierProvider<DeleteProductController, void>(
  DeleteProductController.new,
);

class DeleteProductController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> delete({
    required int inventoryId,
    required int inventoryProductId,
    required String productName,
    required String confirmation,
  }) async {
    state = const AsyncLoading();

    try {
      final input = DeleteProductInput.parse(
        inventoryProductId: inventoryProductId,
        productName: productName,
        confirmation: confirmation,
      );

      await ref.read(productRepositoryProvider).deleteProduct(input);
      ref.invalidate(productDetailProvider(inventoryProductId));
      ref.invalidate(inventoryProductsProvider(InventoryProductsQuery(inventoryId: inventoryId)));
      ref.invalidate(stockMovementsProvider);
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
