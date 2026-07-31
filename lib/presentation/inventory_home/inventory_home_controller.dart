import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/inventory/inventory.dart';

final inventoriesListProvider = FutureProvider<List<Inventory>>((ref) {
  return ref.watch(inventoryRepositoryProvider).fetchActiveInventories();
});
