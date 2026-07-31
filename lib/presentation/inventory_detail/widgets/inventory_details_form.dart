import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:inventory/domain/inventory/inventory.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import '/gen/strings.g.dart';
import '/presentation/inventory_detail/inventory_detail_controller.dart';

class InventoryDetailsForm extends ConsumerStatefulWidget {
  const InventoryDetailsForm({
    super.key,
    required this.inventory,
    required this.productsAsync,
    required this.onImportPressed,
    required this.onExportPressed,
    required this.onDeletePressed,
  });

  final Inventory inventory;
  final AsyncValue<List<InventoryProductSummary>> productsAsync;
  final VoidCallback onImportPressed;
  final VoidCallback onExportPressed;
  final VoidCallback onDeletePressed;

  @override
  ConsumerState<InventoryDetailsForm> createState() => _InventoryDetailsFormState();
}

class _InventoryDetailsFormState extends ConsumerState<InventoryDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.inventory.name);
    _descriptionController = TextEditingController(text: widget.inventory.description);
  }

  @override
  void didUpdateWidget(covariant InventoryDetailsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.inventory.id != widget.inventory.id ||
        oldWidget.inventory.name != widget.inventory.name ||
        oldWidget.inventory.description != widget.inventory.description) {
      _nameController.text = widget.inventory.name;
      _descriptionController.text = widget.inventory.description ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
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
                    decoration: InputDecoration(labelText: context.t.inventory.fields.nameLabel),
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return context.t.inventory.detail.nameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      labelText: context.t.inventory.fields.descriptionLabel,
                      hintText: context.t.inventory.fields.descriptionHint,
                    ),
                    minLines: 2,
                    maxLines: 4,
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
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(context.t.inventory.detail.productCountLabel),
            trailing: widget.productsAsync.when(
              data: (products) => Text(products.length.toString(), style: Theme.of(context).textTheme.titleLarge),
              error: (error, stackTrace) => const Text('—'),
              loading: () => const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t.inventory.detail.dataActionsTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.onImportPressed,
                        icon: const Icon(Icons.file_upload_outlined),
                        label: Text(context.t.inventory.detail.importCta),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.onExportPressed,
                        icon: const Icon(Icons.file_download_outlined),
                        label: Text(context.t.inventory.detail.exportCta),
                      ),
                    ),
                  ],
                ),
              ],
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
            label: Text(context.t.inventory.detail.deleteCta),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref
          .read(updateInventoryControllerProvider.notifier)
          .save(inventoryId: widget.inventory.id, name: _nameController.text, description: _descriptionController.text);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
