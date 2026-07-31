import 'package:flutter/material.dart';
import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:material_symbols_icons/symbols.dart';

class StockMovementListItem extends StatelessWidget {
  const StockMovementListItem({required this.movement, super.key});

  final StockMovement movement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNegative = movement.quantityDelta < 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    movement.productName,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  _formatQuantity(movement.quantityDelta),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isNegative ? theme.colorScheme.error : theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _StockMovementMetadataRow(icon: _typeIcon(movement.type), text: _typeLabel(context, movement.type)),
            const SizedBox(height: 4),
            _StockMovementMetadataRow(icon: Symbols.schedule, text: _formatDateTime(movement.occurredAt)),
            if (movement.note?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 8),
              Text(movement.note!.trim(), style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }

  IconData _typeIcon(StockMovementType type) {
    return switch (type) {
      StockMovementType.stockIn => Symbols.login,
      StockMovementType.stockOut => Symbols.logout,
      StockMovementType.adjustment => Symbols.edit,
    };
  }

  String _typeLabel(BuildContext context, StockMovementType type) {
    return switch (type) {
      StockMovementType.stockIn => context.t.inventory.productDetail.operationIn,
      StockMovementType.stockOut => context.t.inventory.productDetail.operationOut,
      StockMovementType.adjustment => context.t.inventory.productDetail.operationAdjustment,
    };
  }

  String _formatQuantity(double quantity) {
    final prefix = quantity > 0 ? '+' : '';
    if (quantity % 1 == 0) {
      return '$prefix${quantity.toInt()}';
    }
    return '$prefix${quantity.toStringAsFixed(2)}';
  }

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }
}

class _StockMovementMetadataRow extends StatelessWidget {
  const _StockMovementMetadataRow({required this.icon, required this.text});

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
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
