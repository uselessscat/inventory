import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '/gen/strings.g.dart';

class InventoryEmptyState extends StatelessWidget {
  const InventoryEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Icon(Symbols.inventory_2, size: 52, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            context.t.inventory.home.emptyTitle,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            context.t.inventory.home.emptyDescription,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
