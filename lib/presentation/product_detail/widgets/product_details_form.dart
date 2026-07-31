import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/domain/product/product_detail.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:inventory/presentation/product_detail/product_detail_controller.dart';
import 'package:inventory/presentation/shared/widgets/barcode_scan_button.dart';
import 'package:inventory/presentation/shared/widgets/category_input.dart';

class ProductDetailsForm extends ConsumerStatefulWidget {
  const ProductDetailsForm({
    required this.inventoryId,
    required this.product,
    required this.onDeletePressed,
    super.key,
  });

  final int inventoryId;
  final ProductDetail product;
  final VoidCallback onDeletePressed;

  @override
  ConsumerState<ProductDetailsForm> createState() => _ProductDetailsFormState();
}

class _ProductDetailsFormState extends ConsumerState<ProductDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _descriptionController;
  final _categoryController = TextEditingController();
  final _categoryFocusNode = FocusNode();
  late List<String> _categories;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _barcodeController = TextEditingController(text: widget.product.barcode);
    _descriptionController = TextEditingController(text: widget.product.description);
    _categories = [...widget.product.categoryNames];
  }

  @override
  void didUpdateWidget(covariant ProductDetailsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.productId != widget.product.productId) {
      _nameController.text = widget.product.name;
      _barcodeController.text = widget.product.barcode ?? '';
      _descriptionController.text = widget.product.description ?? '';
      _categories = [...widget.product.categoryNames];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _categoryFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: context.t.inventory.productDialog.nameLabel),
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return context.t.inventory.productDialog.nameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _barcodeController,
                    decoration: InputDecoration(
                      labelText: context.t.inventory.productDialog.barcodeLabel,
                      suffixIcon: BarcodeScanButton(controller: _barcodeController),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: InputDecoration(labelText: context.t.inventory.productDialog.descriptionLabel),
                    minLines: 2,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 12),
                  CategoryInput(
                    controller: _categoryController,
                    focusNode: _categoryFocusNode,
                    categories: _categories,
                    labelText: context.t.inventory.productDialog.categoriesLabel,
                    hintText: context.t.inventory.productDialog.categoriesHint,
                    helperText: context.t.inventory.productDialog.categoriesHelper,
                    removeTooltip: (category) => context.t.inventory.productDialog.removeCategory(name: category),
                    onAdd: _addCategory,
                    onRemove: _removeCategory,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _submit,
                      child: _isSaving
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(context.t.common.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: widget.onDeletePressed,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            icon: const Icon(Icons.delete_forever_outlined),
            label: Text(context.t.inventory.productDetail.deleteCta),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _addCategory(_categoryController.text);

    setState(() {
      _isSaving = true;
    });

    try {
      await ref
          .read(updateProductControllerProvider.notifier)
          .save(
            inventoryId: widget.inventoryId,
            inventoryProductId: widget.product.inventoryProductId,
            productId: widget.product.productId,
            name: _nameController.text,
            description: _descriptionController.text,
            barcode: _barcodeController.text,
            categoryNames: _categories,
          );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _addCategory(String value) {
    final normalized = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    _categoryController.clear();

    if (normalized.isEmpty || _categories.any((category) => category.toLowerCase() == normalized.toLowerCase())) {
      return;
    }

    setState(() {
      _categories.add(normalized);
    });
  }

  void _removeCategory(String category) {
    setState(() {
      _categories.remove(category);
    });
  }
}
