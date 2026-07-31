import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/gen/strings.g.dart';

import 'inventory_import_export_controller.dart';

class InventoryImportExportPage extends ConsumerWidget {
  const InventoryImportExportPage({super.key, required this.inventoryId, required this.mode});

  final int inventoryId;
  final ImportExportMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = InventoryImportExportArgs(inventoryId: inventoryId, mode: mode);
    final stateAsync = ref.watch(inventoryImportExportProvider(args));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _goBack(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => _goBack(context)),
          title: Text(
            mode == ImportExportMode.import
                ? context.t.inventory.importExport.importTitle
                : context.t.inventory.importExport.exportTitle,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: stateAsync.when(
              data: (state) => _LogView(state: state),
              error: (error, stackTrace) => _ErrorView(error: error.toString()),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () => _goBack(context),
              child: Text(context.t.inventory.importExport.backCta),
            ),
          ),
        ),
      ),
    );
  }

  void _goBack(BuildContext context) {
    context.go('/inventories/$inventoryId');
  }
}

class _LogView extends StatelessWidget {
  const _LogView({required this.state});

  final ImportExportState state;

  @override
  Widget build(BuildContext context) {
    if (state.logs.isEmpty) {
      return Center(child: Text(context.t.inventory.importExport.emptyLog));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView.builder(
              itemCount: state.logs.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(state.logs[index], style: Theme.of(context).textTheme.bodyMedium),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('${context.t.inventory.importExport.unexpectedError}: $error', textAlign: TextAlign.center),
    );
  }
}
