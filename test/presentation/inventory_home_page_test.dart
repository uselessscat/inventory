import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/inventory/inventory.dart';
import 'package:inventory/presentation/create_inventory/create_inventory_page.dart';
import 'package:inventory/presentation/inventory_home/inventory_home_controller.dart';
import 'package:inventory/presentation/inventory_home/inventory_home_page.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'fakes.dart';
import 'pump_inventory_app.dart';

void main() {
  testWidgets('renders inventory list', (tester) async {
    final inventories = [
      Inventory(
        id: 1,
        name: 'Bodega Central',
        description: 'Productos y repuestos',
        createdAt: DateTime(2026, 7, 4, 10, 30),
      ),
    ];

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [inventoriesListProvider.overrideWith((ref) => Future.value(inventories))],
        child: const MaterialApp(home: InventoryHomePage()),
      ),
    );

    await tester.pump();

    expect(find.text('Inventarios'), findsOneWidget);
    expect(find.text('Bodega Central'), findsOneWidget);
    expect(find.text('Productos y repuestos'), findsOneWidget);
  });

  testWidgets('opens create inventory page', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const InventoryHomePage()),
        GoRoute(path: '/inventories/new', builder: (context, state) => const CreateInventoryPage()),
      ],
    );

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [
          inventoriesListProvider.overrideWith((ref) => Future.value(const [])),
          inventoryRepositoryProvider.overrideWithValue(FakeInventoryRepository()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pump();
    await tester.tap(find.byIcon(Symbols.add_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Nuevo inventario'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
  });
}
