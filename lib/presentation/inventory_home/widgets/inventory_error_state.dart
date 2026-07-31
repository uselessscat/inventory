import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '/gen/strings.g.dart';

class InventoryErrorState extends StatelessWidget {
  const InventoryErrorState({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Icon(Symbols.error_rounded, size: 52, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            context.t.inventory.home.errorTitle,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: Text(context.t.common.retry)),
        ],
      ),
    );
  }
}
