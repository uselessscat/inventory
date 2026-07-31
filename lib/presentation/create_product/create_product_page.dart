import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:inventory/presentation/shared/widgets/barcode_scan_button.dart';
import 'package:inventory/presentation/shared/widgets/category_input.dart';

import 'create_product_controller.dart';

class CreateProductPage extends ConsumerStatefulWidget {
  const CreateProductPage({super.key, required this.inventoryId});

  final int inventoryId;

  @override
  ConsumerState<CreateProductPage> createState() => _CreateProductPageState();
}

class _CreateProductPageState extends ConsumerState<CreateProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _categoryController = TextEditingController();
  final _categoryFocusNode = FocusNode();
  final List<String> _categories = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _barcodeController.dispose();
    _categoryController.dispose();
    _categoryFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.inventory.productDialog.title)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: context.t.inventory.productDialog.nameLabel,
                hintText: context.t.inventory.productDialog.nameHint,
              ),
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
                hintText: context.t.inventory.productDialog.barcodeHint,
                suffixIcon: BarcodeScanButton(controller: _barcodeController),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: context.t.inventory.productDialog.descriptionLabel,
                hintText: context.t.inventory.productDialog.descriptionHint,
              ),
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
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: _isSaving ? null : () => context.pop(), child: Text(context.t.common.cancel)),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.t.common.save),
              ),
            ],
          ),
        ),
      ),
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
          .read(createProductControllerProvider.notifier)
          .create(
            inventoryId: widget.inventoryId,
            name: _nameController.text,
            description: _descriptionController.text,
            barcode: _barcodeController.text,
            categoryNames: _categories,
          );
      if (mounted) {
        context.pop();
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.t.inventory.productDialog.createError(details: error.toString()))));
      setState(() {
        _isSaving = false;
      });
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
