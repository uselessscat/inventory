import 'package:flutter/material.dart';

class CategoryInput extends StatelessWidget {
  const CategoryInput({
    required this.controller,
    required this.focusNode,
    required this.categories,
    required this.labelText,
    required this.hintText,
    required this.helperText,
    required this.removeTooltip,
    required this.onAdd,
    required this.onRemove,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> categories;
  final String labelText;
  final String hintText;
  final String helperText;
  final String Function(String category) removeTooltip;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: labelText,
        helperText: helperText,
        border: const OutlineInputBorder(),
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      isEmpty: categories.isEmpty && controller.text.isEmpty,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (categories.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in categories)
                  InputChip(
                    label: Text(category),
                    deleteButtonTooltipMessage: removeTooltip(category),
                    onDeleted: () => onRemove(category),
                  ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          TextField(
            key: const ValueKey('product-categories-input'),
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(border: InputBorder.none, hintText: hintText, isDense: true),
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              onAdd(value);
              focusNode.requestFocus();
            },
          ),
        ],
      ),
    );
  }
}
