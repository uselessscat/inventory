import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/presentation/inventory_import_export/inventory_import_export_controller.dart';
import 'package:inventory/presentation/inventory_import_export/inventory_import_export_page.dart';

import 'pump_inventory_app.dart';

void main() {
  testWidgets('renders export log and back button', (tester) async {
    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [
          inventoryImportExportProvider.overrideWith((ref, args) async {
            return const ImportExportState(logs: ['1 productos encontrados.', 'Archivo generado.']);
          }),
        ],
        child: const MaterialApp(home: InventoryImportExportPage(inventoryId: 1, mode: ImportExportMode.export)),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('Exportar datos'), findsOneWidget);
    expect(find.text('1 productos encontrados.'), findsOneWidget);
    expect(find.text('Archivo generado.'), findsOneWidget);
    expect(find.text('Volver'), findsOneWidget);
  });

  testWidgets('renders import log and back button', (tester) async {
    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [
          inventoryImportExportProvider.overrideWith((ref, args) async {
            return const ImportExportState(logs: ['Producto procesado: Café', '1 movimientos importados.']);
          }),
        ],
        child: const MaterialApp(home: InventoryImportExportPage(inventoryId: 1, mode: ImportExportMode.import)),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('Importar datos'), findsOneWidget);
    expect(find.text('Producto procesado: Café'), findsOneWidget);
    expect(find.text('1 movimientos importados.'), findsOneWidget);
    expect(find.text('Volver'), findsOneWidget);
  });
}
