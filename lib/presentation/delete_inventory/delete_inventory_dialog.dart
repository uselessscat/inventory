import 'package:flutter/material.dart';

import '/gen/strings.g.dart';

class DeleteInventoryDialog extends StatefulWidget {
  const DeleteInventoryDialog({super.key, required this.inventoryName, required this.onDelete});

  final String inventoryName;
  final Future<void> Function(String confirmation) onDelete;

  @override
  State<DeleteInventoryDialog> createState() => _DeleteInventoryDialogState();
}

class _DeleteInventoryDialogState extends State<DeleteInventoryDialog> {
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
      title: Text(context.t.inventory.detail.deleteDialogTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t.inventory.detail.deleteDialogMessage(name: widget.inventoryName)),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('delete-inventory-confirmation'),
              controller: _confirmationController,
              autofocus: true,
              decoration: InputDecoration(labelText: context.t.inventory.detail.deleteConfirmationLabel),
              validator: (value) {
                final confirmation = value?.trim() ?? '';
                if (confirmation.isEmpty) {
                  return context.t.inventory.detail.deleteConfirmationRequired;
                }
                if (confirmation != widget.inventoryName) {
                  return context.t.inventory.detail.deleteConfirmationMismatch;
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
              : Text(context.t.inventory.detail.deleteDefinitiveCta),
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
          _errorMessage = context.t.inventory.detail.deleteError(details: error);
        });
      }
    }
  }
}
