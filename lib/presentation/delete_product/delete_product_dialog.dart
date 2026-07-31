import 'package:flutter/material.dart';
import 'package:inventory/gen/strings.g.dart';

class DeleteProductDialog extends StatefulWidget {
  const DeleteProductDialog({required this.productName, required this.onDelete, super.key});

  final String productName;
  final Future<void> Function(String confirmation) onDelete;

  @override
  State<DeleteProductDialog> createState() => _DeleteProductDialogState();
}

class _DeleteProductDialogState extends State<DeleteProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _confirmationController = TextEditingController();
  bool _isDeleting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(context.t.inventory.productDetail.deleteDialogTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t.inventory.productDetail.deleteDialogMessage(name: widget.productName)),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('delete-product-confirmation'),
              controller: _confirmationController,
              autofocus: true,
              decoration: InputDecoration(labelText: context.t.inventory.productDetail.deleteConfirmationLabel),
              validator: (value) {
                final confirmation = value?.trim() ?? '';
                if (confirmation.isEmpty) {
                  return context.t.inventory.productDetail.deleteConfirmationRequired;
                }
                if (confirmation != widget.productName) {
                  return context.t.inventory.productDetail.deleteConfirmationMismatch;
                }
                return null;
              },
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(_errorMessage!, style: TextStyle(color: colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isDeleting ? null : () => Navigator.of(context).pop(),
          child: Text(context.t.common.cancel),
        ),
        FilledButton(
          onPressed: _isDeleting ? null : _delete,
          style: FilledButton.styleFrom(backgroundColor: colorScheme.error, foregroundColor: colorScheme.onError),
          child: _isDeleting
              ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(context.t.inventory.productDetail.deleteDefinitiveCta),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await widget.onDelete(_confirmationController.text);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isDeleting = false;
          _errorMessage = context.t.inventory.productDetail.deleteError(details: error);
        });
      }
    }
  }
}
