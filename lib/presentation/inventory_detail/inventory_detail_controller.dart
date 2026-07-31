import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/inventory/inventory.dart';
import 'package:inventory/domain/inventory/update_inventory_input.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/presentation/inventory_home/inventory_home_controller.dart';

final inventoryDetailProvider = FutureProvider.family<Inventory?, int>((ref, inventoryId) {
  return ref.watch(inventoryRepositoryProvider).fetchInventoryById(inventoryId);
});

final inventoryProductsProvider = FutureProvider.family<List<InventoryProductSummary>, InventoryProductsQuery>((
  ref,
  query,
) {
  return ref
      .watch(stockRepositoryProvider)
      .fetchInventoryProducts(inventoryId: query.inventoryId, search: query.search);
});

final updateInventoryControllerProvider = AsyncNotifierProvider<UpdateInventoryController, void>(
  UpdateInventoryController.new,
);

class InventoryProductsQuery {
  const InventoryProductsQuery({required this.inventoryId, this.search = ''});

  final int inventoryId;
  final String search;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InventoryProductsQuery && other.inventoryId == inventoryId && other.search == search;
  }

  @override
  int get hashCode => Object.hash(inventoryId, search);
}

class UpdateInventoryController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> save({required int inventoryId, required String name, String? description}) async {
    state = const AsyncLoading();

    try {
      final input = UpdateInventoryInput.parse(inventoryId: inventoryId, name: name, description: description);

      await ref.read(inventoryRepositoryProvider).updateInventory(input);
      ref.invalidate(inventoryDetailProvider(inventoryId));
      ref.invalidate(inventoriesListProvider);
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
