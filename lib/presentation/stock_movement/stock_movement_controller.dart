import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/stock/create_stock_movement_input.dart';
import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/presentation/inventory_detail/inventory_detail_controller.dart';

final stockMovementsProvider = FutureProvider.family<List<StockMovement>, StockMovementsQuery>((ref, query) {
  return ref
      .watch(stockRepositoryProvider)
      .fetchStockMovements(inventoryId: query.inventoryId, inventoryProductId: query.inventoryProductId);
});

final createStockMovementControllerProvider = AsyncNotifierProvider<CreateStockMovementController, void>(
  CreateStockMovementController.new,
);

class StockMovementsQuery {
  const StockMovementsQuery({required this.inventoryId, this.inventoryProductId});

  final int inventoryId;
  final int? inventoryProductId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is StockMovementsQuery &&
            other.inventoryId == inventoryId &&
            other.inventoryProductId == inventoryProductId;
  }

  @override
  int get hashCode => Object.hash(inventoryId, inventoryProductId);
}

class CreateStockMovementController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> create({
    required int inventoryId,
    required int inventoryProductId,
    required StockMovementType type,
    required String quantity,
    String? note,
  }) async {
    state = const AsyncLoading();

    try {
      final input = CreateStockMovementInput.parse(
        inventoryProductId: inventoryProductId,
        type: type,
        quantity: quantity,
        note: note,
      );

      await ref.read(stockRepositoryProvider).createStockMovement(input);
      ref.invalidate(inventoryProductsProvider(InventoryProductsQuery(inventoryId: inventoryId)));
      ref.invalidate(stockMovementsProvider(StockMovementsQuery(inventoryId: inventoryId)));
      ref.invalidate(
        stockMovementsProvider(StockMovementsQuery(inventoryId: inventoryId, inventoryProductId: inventoryProductId)),
      );
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
