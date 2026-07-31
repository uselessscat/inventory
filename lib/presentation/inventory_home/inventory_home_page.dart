import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'inventory_home_controller.dart';
import 'widgets/inventory_empty_state.dart';
import 'widgets/inventory_error_state.dart';
import 'widgets/inventory_list.dart';

/// Description: Lists the user's inventories and their current contents.
///
/// Actions available: Create, refresh, retry loading, and open an inventory.
class InventoryHomePage extends ConsumerWidget {
  const InventoryHomePage({super.key});

  static const _bottomListPadding = 112.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoriesAsync = ref.watch(inventoriesListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.t.inventory.home.title)),
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'create-inventory',
        onPressed: () => context.push('/inventories/new'),
        shape: const CircleBorder(),
        child: const Icon(Symbols.add_rounded),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(inventoriesListProvider.future),
        child: inventoriesAsync.when(
          data: (inventories) {
            if (inventories.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 24, 24, _bottomListPadding),
                children: const [InventoryEmptyState()],
              );
            }

            return InventoryList(
              inventories: inventories,
              bottomPadding: _bottomListPadding,
              onInventoryTap: (inventory) {
                context.go('/inventories/${inventory.id}');
              },
            );
          },
          error: (error, stackTrace) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, _bottomListPadding),
              children: [InventoryErrorState(error: error, onRetry: () => ref.invalidate(inventoriesListProvider))],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
