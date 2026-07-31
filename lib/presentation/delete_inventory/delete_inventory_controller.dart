import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/inventory/delete_inventory_input.dart';
import 'package:inventory/presentation/inventory_detail/inventory_detail_controller.dart';
import 'package:inventory/presentation/inventory_home/inventory_home_controller.dart';
import 'package:inventory/presentation/stock_movement/stock_movement_controller.dart';

final deleteInventoryControllerProvider = AsyncNotifierProvider<DeleteInventoryController, void>(
  DeleteInventoryController.new,
);

class DeleteInventoryController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> delete({required int inventoryId, required String inventoryName, required String confirmation}) async {
    state = const AsyncLoading();

    try {
      final input = DeleteInventoryInput.parse(
        inventoryId: inventoryId,
        inventoryName: inventoryName,
        confirmation: confirmation,
      );

      await ref.read(inventoryRepositoryProvider).deleteInventory(input);
      ref.invalidate(inventoryDetailProvider(inventoryId));
      ref.invalidate(inventoriesListProvider);
      ref.invalidate(inventoryProductsProvider);
      ref.invalidate(stockMovementsProvider);
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
