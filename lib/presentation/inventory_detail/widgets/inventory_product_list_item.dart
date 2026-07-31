import 'package:flutter/material.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:material_symbols_icons/symbols.dart';

class InventoryProductListItem extends StatelessWidget {
  const InventoryProductListItem({super.key, required this.product, this.onTap});

  final InventoryProductSummary product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _formatQuantity(product.quantity),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _ProductMetadataRow(
                icon: Symbols.barcode,
                text: product.barcode?.trim().isNotEmpty == true
                    ? product.barcode!.trim()
                    : context.t.inventory.detail.noBarcode,
              ),
              if (product.categoryNames.isNotEmpty) ...[
                const SizedBox(height: 4),
                _ProductMetadataRow(icon: Symbols.sell, text: product.categoryNames.join(' · ')),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatQuantity(double quantity) {
    if (quantity % 1 == 0) {
      return quantity.toInt().toString();
    }
    return quantity.toStringAsFixed(2);
  }
}

class _ProductMetadataRow extends StatelessWidget {
  const _ProductMetadataRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
