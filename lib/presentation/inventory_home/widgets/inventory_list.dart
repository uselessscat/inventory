import 'package:flutter/material.dart';

import 'package:inventory/domain/inventory/inventory.dart';
import 'inventory_list_item.dart';

class InventoryList extends StatelessWidget {
  const InventoryList({super.key, required this.inventories, required this.bottomPadding, this.onInventoryTap});

  final List<Inventory> inventories;
  final double bottomPadding;
  final ValueChanged<Inventory>? onInventoryTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
      itemCount: inventories.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final inventory = inventories[index];
        return InventoryListItem(
          inventory: inventory,
          onTap: onInventoryTap == null
              ? null
              : () {
                  onInventoryTap!(inventory);
                },
        );
      },
    );
  }
}
