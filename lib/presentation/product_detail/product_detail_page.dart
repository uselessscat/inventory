import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/domain/product/product_detail.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:inventory/presentation/delete_product/delete_product_controller.dart';
import 'package:inventory/presentation/delete_product/delete_product_dialog.dart';
import 'package:inventory/presentation/stock_movement/stock_movement_controller.dart';
import 'package:inventory/presentation/stock_movement/widgets/stock_movement_form.dart';
import 'package:inventory/presentation/stock_movement/widgets/stock_movements_list.dart';
import 'product_detail_controller.dart';
import 'widgets/product_details_form.dart';

/// Description: Shows a product's details, stock operations, and movement
/// history within an inventory.
///
/// Actions available: Edit product details; record stock in, stock out, or an
/// adjustment; review or retry movement history; switch tabs; and return to the
/// inventory.
class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({super.key, required this.inventoryId, required this.inventoryProductId});

  final int inventoryId;
  final int inventoryProductId;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  _ProductDetailTab _selectedTab = _ProductDetailTab.operation;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.inventoryProductId));
    final movementsQuery = StockMovementsQuery(
      inventoryId: widget.inventoryId,
      inventoryProductId: widget.inventoryProductId,
    );
    final movementsAsync = ref.watch(stockMovementsProvider(movementsQuery));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _goBack(context);
        }
      },
      child: productAsync.when(
        data: (product) {
          final title = product?.name ?? context.t.inventory.productDetail.notFoundTitle;

          return Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => _goBack(context)),
              title: Text(title),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SegmentedButton<_ProductDetailTab>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: _ProductDetailTab.operation,
                        label: Text(context.t.inventory.productDetail.operationTab),
                      ),
                      ButtonSegment(
                        value: _ProductDetailTab.transactions,
                        label: Text(context.t.inventory.productDetail.transactionsTab),
                      ),
                      ButtonSegment(
                        value: _ProductDetailTab.details,
                        label: Text(context.t.inventory.productDetail.detailsTab),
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
                    _ProductDetailTab.operation => StockMovementForm(
                      inventoryId: widget.inventoryId,
                      inventoryProductId: widget.inventoryProductId,
                    ),
                    _ProductDetailTab.transactions => StockMovementsList(
                      movementsAsync: movementsAsync,
                      onRetry: () => ref.invalidate(stockMovementsProvider),
                    ),
                    _ProductDetailTab.details =>
                      product == null
                          ? _ProductNotFound()
                          : ProductDetailsForm(
                              inventoryId: widget.inventoryId,
                              product: product,
                              onDeletePressed: () => _showDeleteProductDialog(context, product),
                            ),
                  },
                ),
              ],
            ),
          );
        },
        error: (error, stackTrace) {
          return Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => _goBack(context)),
              title: Text(context.t.inventory.productDetail.errorTitle),
            ),
            body: Center(child: Text(error.toString())),
          );
        },
        loading: () => Scaffold(
          appBar: AppBar(leading: BackButton(onPressed: () => _goBack(context))),
          body: const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  void _goBack(BuildContext context) {
    context.go('/inventories/${widget.inventoryId}');
  }

  Future<void> _showDeleteProductDialog(BuildContext context, ProductDetail product) async {
    final deleted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DeleteProductDialog(
        productName: product.name,
        onDelete: (confirmation) {
          return ref
              .read(deleteProductControllerProvider.notifier)
              .delete(
                inventoryId: widget.inventoryId,
                inventoryProductId: product.inventoryProductId,
                productName: product.name,
                confirmation: confirmation,
              );
        },
      ),
    );

    if (deleted == true && context.mounted) {
      context.go('/inventories/${widget.inventoryId}');
    }
  }
}

enum _ProductDetailTab { operation, transactions, details }

class _ProductNotFound extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text(context.t.inventory.productDetail.notFoundTitle));
  }
}
