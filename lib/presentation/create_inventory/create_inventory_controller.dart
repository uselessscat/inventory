import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/inventory/create_inventory_input.dart';
import 'package:inventory/presentation/inventory_home/inventory_home_controller.dart';

final createInventoryControllerProvider = AsyncNotifierProvider<CreateInventoryController, void>(
  CreateInventoryController.new,
);

class CreateInventoryController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> create({required String name, String? description}) async {
    state = const AsyncLoading();

    try {
      final input = CreateInventoryInput.parse(name: name, description: description);

      await ref.read(inventoryRepositoryProvider).createInventory(input);
      ref.invalidate(inventoriesListProvider);
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
