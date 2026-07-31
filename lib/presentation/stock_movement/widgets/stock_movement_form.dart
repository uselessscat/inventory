import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:inventory/domain/stock/stock_movement.dart';
import '/gen/strings.g.dart';
import '/presentation/stock_movement/stock_movement_controller.dart';

class StockMovementForm extends ConsumerStatefulWidget {
  const StockMovementForm({super.key, required this.inventoryId, required this.inventoryProductId});

  final int inventoryId;
  final int inventoryProductId;

  @override
  ConsumerState<StockMovementForm> createState() => _StockMovementFormState();
}

class _StockMovementFormState extends ConsumerState<StockMovementForm> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _noteController = TextEditingController();
  StockMovementType _type = StockMovementType.stockIn;
  bool _isSaving = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<StockMovementType>(
                    initialValue: _type,
                    decoration: InputDecoration(labelText: context.t.inventory.productDetail.operationTypeLabel),
                    items: [
                      DropdownMenuItem(
                        value: StockMovementType.stockIn,
                        child: Text(context.t.inventory.productDetail.operationIn),
                      ),
                      DropdownMenuItem(
                        value: StockMovementType.stockOut,
                        child: Text(context.t.inventory.productDetail.operationOut),
                      ),
                      DropdownMenuItem(
                        value: StockMovementType.adjustment,
                        child: Text(context.t.inventory.productDetail.operationAdjustment),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _type = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          _QuantityStepRow(amount: 1, onPressed: _addQuantity),
                          const SizedBox(height: 8),
                          _QuantityStepRow(amount: 10, onPressed: _addQuantity),
                          const SizedBox(height: 8),
                          _QuantityStepRow(amount: 100, onPressed: _addQuantity),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _quantityController,
                          decoration: InputDecoration(labelText: context.t.inventory.productDetail.quantityLabel),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          validator: (value) {
                            final parsed = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
                            if (parsed == null ||
                                parsed == 0 ||
                                (_type != StockMovementType.adjustment && parsed < 0)) {
                              return context.t.inventory.productDetail.quantityRequired;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteController,
                    decoration: InputDecoration(
                      labelText: context.t.inventory.productDetail.noteLabel,
                      hintText: context.t.inventory.productDetail.noteHint,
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
      ],
    );
  }

  void _addQuantity(int delta) {
    final current = double.tryParse(_quantityController.text.trim().replaceAll(',', '.'));
    final next = (current ?? 0) + delta;
    final text = next == next.truncateToDouble() ? next.toInt().toString() : next.toString();

    _quantityController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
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
          .read(createStockMovementControllerProvider.notifier)
          .create(
            inventoryId: widget.inventoryId,
            inventoryProductId: widget.inventoryProductId,
            type: _type,
            quantity: _quantityController.text,
            note: _noteController.text,
          );
      if (mounted) {
        _noteController.clear();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}

class _QuantityStepRow extends StatelessWidget {
  const _QuantityStepRow({required this.amount, required this.onPressed});

  final int amount;
  final ValueChanged<int> onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _QuickQuantityButton(value: -amount, onPressed: onPressed),
        const SizedBox(width: 8),
        _QuickQuantityButton(value: amount, onPressed: onPressed),
      ],
    );
  }
}

class _QuickQuantityButton extends StatelessWidget {
  const _QuickQuantityButton({required this.value, required this.onPressed});

  final int value;
  final ValueChanged<int> onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = value > 0 ? '+$value' : value.toString();

    return SizedBox(
      width: 56,
      child: OutlinedButton(
        onPressed: () => onPressed(value),
        style: OutlinedButton.styleFrom(
          foregroundColor: value < 0 ? colorScheme.error : colorScheme.primary,
          padding: EdgeInsets.zero,
        ),
        child: Text(label),
      ),
    );
  }
}
