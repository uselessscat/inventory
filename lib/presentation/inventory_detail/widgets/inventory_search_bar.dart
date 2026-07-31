import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '/gen/strings.g.dart';

class InventorySearchBar extends StatelessWidget {
  const InventorySearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onCreatePressed,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onCreatePressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding > 0 ? 8 : 16),
        child: Row(
          children: [
            Expanded(
              child: SearchBar(
                controller: controller,
                hintText: context.t.inventory.detail.searchHint,
                leading: Icon(Symbols.search_rounded, color: theme.colorScheme.onSurfaceVariant),
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 12),
            Tooltip(
              message: context.t.inventory.detail.createProductCta,
              child: FloatingActionButton.small(
                heroTag: 'create-product',
                onPressed: onCreatePressed,
                shape: const CircleBorder(),
                child: const Icon(Symbols.add_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
