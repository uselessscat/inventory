import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/gen/strings.g.dart';

import 'stock_movement_list_item.dart';

class StockMovementsList extends StatelessWidget {
  const StockMovementsList({super.key, required this.movementsAsync, required this.onRetry});

  final AsyncValue<List<StockMovement>> movementsAsync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return movementsAsync.when(
      data: (movements) {
        if (movements.isEmpty) {
          return _StockMovementsEmptyState();
        }

        final sortedMovements = [...movements]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
        final items = <Widget>[];
        DateTime? previousDay;

        for (final movement in sortedMovements) {
          final occurredAt = movement.occurredAt.toLocal();
          final day = DateTime(occurredAt.year, occurredAt.month, occurredAt.day);
          if (previousDay != day) {
            items.add(_StockMovementDateHeader(day: day));
            previousDay = day;
          }
          items.add(StockMovementListItem(movement: movement));
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) => items[index],
        );
      },
      error: (error, stackTrace) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.t.inventory.productDetail.movementsError, textAlign: TextAlign.center),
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

class _StockMovementDateHeader extends StatelessWidget {
  const _StockMovementDateHeader({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      key: ValueKey(('stock-movement-day', day)),
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
      child: Text(
        _formatDate(day),
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _formatDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day/$month/${value.year}';
  }
}

class _StockMovementsEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.t.inventory.productDetail.movementsEmpty,
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
