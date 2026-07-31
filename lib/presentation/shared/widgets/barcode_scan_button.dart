import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:material_symbols_icons/symbols.dart';

Future<void> scanBarcode(
  BuildContext context,
  TextEditingController controller, {
  ValueChanged<String>? onChanged,
}) async {
  final barcode = await context.push<String>('/barcode-scanner');
  if (barcode == null || !context.mounted) {
    return;
  }

  final newText = controller.text + barcode;
  controller
    ..text = newText
    ..selection = TextSelection.collapsed(offset: newText.length);
  onChanged?.call(newText);
}

class BarcodeScanButton extends StatelessWidget {
  const BarcodeScanButton({super.key, required this.controller, this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Symbols.barcode),
      tooltip: context.t.barcodeScanner.scanCta,
      onPressed: () => scanBarcode(context, controller, onChanged: onChanged),
    );
  }
}
