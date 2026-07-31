import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:inventory/domain/stock/inventory_product_summary.dart';
import '/gen/strings.g.dart';
import 'inventory_product_list_item.dart';

class InventoryProductsList extends StatelessWidget {
  const InventoryProductsList({super.key, required this.productsAsync, required this.onRetry, this.onProductTap});

  final AsyncValue<List<InventoryProductSummary>> productsAsync;
  final VoidCallback onRetry;
  final ValueChanged<InventoryProductSummary>? onProductTap;

  @override
  Widget build(BuildContext context) {
    return productsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return _InventoryProductsEmptyState();
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: products.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final product = products[index];
            return InventoryProductListItem(
              product: product,
              onTap: onProductTap == null
                  ? null
                  : () {
                      onProductTap!(product);
                    },
            );
          },
        );
      },
      error: (error, stackTrace) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.t.inventory.detail.productsError, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(onPressed: onRetry, child: Text(context.t.common.retry)),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}

class _InventoryProductsEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.t.inventory.detail.productsEmpty,
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
