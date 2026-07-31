import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:inventory/domain/inventory/inventory.dart';
import '/gen/strings.g.dart';
import '/presentation/delete_inventory/delete_inventory_controller.dart';
import '/presentation/delete_inventory/delete_inventory_dialog.dart';
import '/presentation/stock_movement/stock_movement_controller.dart';
import '/presentation/stock_movement/widgets/stock_movements_list.dart';
import 'inventory_detail_controller.dart';
import 'widgets/inventory_details_form.dart';
import 'widgets/inventory_products_list.dart';
import 'widgets/inventory_search_bar.dart';

/// Description: Shows an inventory's details, products, and stock movement
/// history.
///
/// Actions available: Edit inventory details; view the product count; access
/// import and export actions; search, create, and open products; switch tabs;
/// retry loading; delete the inventory; and return to the inventory list.
class InventoryDetailPage extends ConsumerStatefulWidget {
  const InventoryDetailPage({super.key, required this.inventoryId});

  final int inventoryId;

  @override
  ConsumerState<InventoryDetailPage> createState() => _InventoryDetailPageState();
}

class _InventoryDetailPageState extends ConsumerState<InventoryDetailPage> {
  final _searchController = TextEditingController();
  String _search = '';
  _InventoryDetailTab _selectedTab = _InventoryDetailTab.products;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inventoryAsync = ref.watch(inventoryDetailProvider(widget.inventoryId));
    final productsQuery = InventoryProductsQuery(inventoryId: widget.inventoryId, search: _search);
    final productsAsync = ref.watch(inventoryProductsProvider(productsQuery));
    final allProductsAsync = ref.watch(
      inventoryProductsProvider(InventoryProductsQuery(inventoryId: widget.inventoryId)),
    );
    final movementsAsync = ref.watch(stockMovementsProvider(StockMovementsQuery(inventoryId: widget.inventoryId)));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _goBack(context);
        }
      },
      child: inventoryAsync.when(
        data: (inventory) {
          final title = inventory?.name ?? context.t.inventory.detail.notFoundTitle;

          return Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => _goBack(context)),
              title: Text(title),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SegmentedButton<_InventoryDetailTab>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: _InventoryDetailTab.products,
                        label: Text(context.t.inventory.detail.productsTab),
                      ),
                      ButtonSegment(
                        value: _InventoryDetailTab.transactions,
                        label: Text(context.t.inventory.detail.transactionsTab),
                      ),
                      ButtonSegment(
                        value: _InventoryDetailTab.details,
                        label: Text(context.t.inventory.detail.detailsTab),
                      ),
                    ],
                    selected: {_selectedTab},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _selectedTab = selection.single;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: switch (_selectedTab) {
                    _InventoryDetailTab.products => InventoryProductsList(
                      productsAsync: productsAsync,
                      onRetry: () => ref.invalidate(inventoryProductsProvider),
                      onProductTap: (product) {
                        context.go('/inventories/${widget.inventoryId}/products/${product.inventoryProductId}');
                      },
                    ),
                    _InventoryDetailTab.transactions => StockMovementsList(
                      movementsAsync: movementsAsync,
                      onRetry: () => ref.invalidate(stockMovementsProvider),
                    ),
                    _InventoryDetailTab.details =>
                      inventory == null
                          ? Center(child: Text(context.t.inventory.detail.notFoundMessage))
                          : InventoryDetailsForm(
                              inventory: inventory,
                              productsAsync: allProductsAsync,
                              onImportPressed: () =>
                                  _showComingSoonMessage(context, context.t.inventory.detail.importComingSoon),
                              onExportPressed: () =>
                                  _showComingSoonMessage(context, context.t.inventory.detail.exportComingSoon),
                              onDeletePressed: () => _showDeleteInventoryDialog(context, inventory),
                            ),
                  },
                ),
              ],
            ),
            bottomNavigationBar: _selectedTab == _InventoryDetailTab.products
                ? InventorySearchBar(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _search = value;
                      });
                    },
                    onCreatePressed: () => context.push('/inventories/${widget.inventoryId}/products/new'),
                  )
                : null,
          );
        },
        error: (error, stackTrace) {
          return Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => _goBack(context)),
              title: Text(context.t.inventory.detail.errorTitle),
            ),
            body: Center(child: Text(error.toString())),
          );
        },
        loading: () {
          return Scaffold(
            appBar: AppBar(leading: BackButton(onPressed: () => _goBack(context))),
            body: const Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }

  void _goBack(BuildContext context) {
    context.go('/');
  }

  void _showComingSoonMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showDeleteInventoryDialog(BuildContext context, Inventory inventory) async {
    final deleted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DeleteInventoryDialog(
        inventoryName: inventory.name,
        onDelete: (confirmation) {
          return ref
              .read(deleteInventoryControllerProvider.notifier)
              .delete(inventoryId: inventory.id, inventoryName: inventory.name, confirmation: confirmation);
        },
      ),
    );

    if (deleted == true && context.mounted) {
      context.go('/');
    }
  }
}

enum _InventoryDetailTab { products, transactions, details }
