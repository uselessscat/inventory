import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/data/local/daos/inventory_dao.dart';
import 'package:inventory/data/local/daos/product_dao.dart';
import 'package:inventory/data/local/database.dart' hide StockMovement;
import 'package:inventory/data/local/providers.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/presentation/create_product/create_product_page.dart';
import 'package:inventory/presentation/inventory_detail/inventory_detail_page.dart';
import 'package:inventory/presentation/inventory_home/inventory_home_controller.dart';
import 'package:inventory/presentation/inventory_home/inventory_home_page.dart';
import 'package:inventory/presentation/product_detail/product_detail_page.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'fakes.dart';
import 'pump_inventory_app.dart';

void main() {
  testWidgets('renders inventory detail products view', (tester) async {
    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [
          inventoryRepositoryProvider.overrideWithValue(FakeInventoryRepository()),
          stockRepositoryProvider.overrideWithValue(
            const FakeStockRepository(
              products: [
                InventoryProductSummary(
                  inventoryProductId: 1,
                  productId: 1,
                  name: 'Café molido',
                  barcode: '780000000001',
                  categoryNames: ['Café', 'Orgánico'],
                  quantity: 12,
                ),
              ],
            ),
          ),
        ],
        child: const MaterialApp(home: InventoryDetailPage(inventoryId: 1)),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('Bodega Central'), findsOneWidget);
    expect(find.text('Productos'), findsOneWidget);
    expect(find.text('Transacciones'), findsOneWidget);
    expect(find.text('Detalles'), findsOneWidget);
    expect(find.text('Café molido'), findsAtLeastNWidgets(1));
    expect(find.text('780000000001'), findsOneWidget);
    expect(find.text('Café · Orgánico'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.byIcon(Symbols.barcode), findsOneWidget);
    expect(find.byIcon(Symbols.sell), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.byIcon(Symbols.add_rounded), findsOneWidget);
  });

  testWidgets('edits inventory details and shows data actions', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final ids = await _insertInventoryProduct(database);

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(home: InventoryDetailPage(inventoryId: ids.inventoryId)),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Detalles'));
    await tester.pumpAndSettle();

    expect(find.text('Cantidad de productos'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Importar'), findsOneWidget);
    expect(find.text('Exportar'), findsOneWidget);
    expect(find.byType(SearchBar), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(0), 'Bodega Norte');
    await tester.enterText(find.byType(TextFormField).at(1), 'Productos refrigerados');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Bodega Norte')), findsOneWidget);
    final inventory = await InventoryDao(database).fetchInventoryById(ids.inventoryId);
    expect(inventory?.description, 'Productos refrigerados');

    await tester.tap(find.text('Importar'));
    await tester.pump();
    expect(find.text('La importación estará disponible próximamente.'), findsOneWidget);
  });

  testWidgets('top and system back return inventory detail to inventories', (tester) async {
    final router = GoRouter(
      initialLocation: '/inventories/1',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const InventoryHomePage()),
        GoRoute(
          path: '/inventories/:inventoryId',
          builder: (context, state) =>
              InventoryDetailPage(inventoryId: int.parse(state.pathParameters['inventoryId']!)),
        ),
      ],
    );

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [
          inventoryRepositoryProvider.overrideWithValue(FakeInventoryRepository()),
          stockRepositoryProvider.overrideWithValue(const FakeStockRepository()),
          inventoriesListProvider.overrideWith((ref) => Future.value(const [])),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pump();
    await tester.pump();
    expect(find.text('Bodega Central'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Inventarios'), findsOneWidget);
    expect(find.text('No hay inventarios'), findsOneWidget);

    router.go('/inventories/1');
    await tester.pumpAndSettle();
    expect(find.text('Bodega Central'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Inventarios'), findsOneWidget);
    expect(find.text('No hay inventarios'), findsOneWidget);
  });

  testWidgets('validates and soft deletes an inventory before returning home', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final ids = await _insertInventoryProduct(database);
    final router = _buildInventoryRouter(ids.inventoryId);

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Detalles'));
    await tester.pumpAndSettle();

    final deleteButton = find.text('Eliminar inventario');
    await tester.scrollUntilVisible(deleteButton, 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    final confirmationField = find.byKey(const ValueKey('delete-inventory-confirmation'));
    await tester.enterText(confirmationField, 'Bodega equivocada');
    await tester.tap(find.text('Eliminar definitivamente'));
    await tester.pump();

    expect(find.text('El nombre ingresado no coincide'), findsOneWidget);
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text('Eliminar inventario')), findsOneWidget);

    await tester.enterText(confirmationField, 'Bodega Central');
    await tester.tap(find.text('Eliminar definitivamente'));
    await tester.pumpAndSettle();

    expect(find.text('Inventarios'), findsOneWidget);
    expect(find.text('No hay inventarios'), findsOneWidget);

    final row = await database
        .customSelect('SELECT deleted_at FROM inventories WHERE id = ?', variables: [Variable<int>(ids.inventoryId)])
        .getSingle();
    expect(row.readNullable<String>('deleted_at'), isNotNull);
  });

  testWidgets('creates product from inventory detail page', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final inventoryId = await database.customInsert('''
      INSERT INTO inventories (name, description, created_at, deleted_at)
      VALUES ('Bodega Central', NULL, '2026-07-04T10:30:00Z', NULL)
    ''', updates: const {});

    final router = _buildInventoryRouter(inventoryId);

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pump();
    await tester.pump();

    await tester.tap(find.byIcon(Symbols.add_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(CreateProductPage), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.enterText(find.byType(TextFormField).at(0), 'Té negro');
    await tester.enterText(find.byType(TextFormField).at(1), '780000000003');
    await tester.enterText(find.byKey(const ValueKey('product-categories-input')), 'Té e infusiones');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(find.text('Té e infusiones'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('product-categories-input')), 'Orgánico premium');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Nuevo producto'), findsNothing);
    expect(find.text('Té negro'), findsOneWidget);
    expect(find.text('780000000003'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    final categories = await database.select(database.categories).get();
    expect(categories.map((category) => category.name), containsAll(['Té e infusiones', 'Orgánico premium']));
    expect(await database.select(database.productCategories).get(), hasLength(2));
  });

  testWidgets('groups movements by day and shows their date and time', (tester) async {
    final newest = DateTime(2026, 7, 18, 15, 30);
    final sameDay = DateTime(2026, 7, 18, 9, 5);
    final previousDay = DateTime(2026, 7, 17, 20, 45);

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [
          inventoryRepositoryProvider.overrideWithValue(FakeInventoryRepository()),
          stockRepositoryProvider.overrideWithValue(
            FakeStockRepository(
              movements: [
                StockMovement(
                  id: 2,
                  inventoryProductId: 1,
                  productName: 'Té negro',
                  type: StockMovementType.stockIn,
                  quantityDelta: 2,
                  occurredAt: sameDay,
                  createdAt: sameDay,
                ),
                StockMovement(
                  id: 1,
                  inventoryProductId: 1,
                  productName: 'Café molido',
                  type: StockMovementType.stockOut,
                  quantityDelta: -3,
                  occurredAt: newest,
                  createdAt: newest,
                ),
                StockMovement(
                  id: 3,
                  inventoryProductId: 1,
                  productName: 'Azúcar',
                  type: StockMovementType.adjustment,
                  quantityDelta: 1,
                  occurredAt: previousDay,
                  createdAt: previousDay,
                ),
              ],
            ),
          ),
        ],
        child: const MaterialApp(home: InventoryDetailPage(inventoryId: 1)),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Transacciones'));
    await tester.pumpAndSettle();

    expect(find.byKey(ValueKey(('stock-movement-day', DateTime(2026, 7, 18)))), findsOneWidget);
    expect(find.byKey(ValueKey(('stock-movement-day', DateTime(2026, 7, 17)))), findsOneWidget);
    expect(find.text('Salida'), findsOneWidget);
    expect(find.text('Entrada'), findsOneWidget);
    expect(find.text('Ajuste'), findsOneWidget);
    expect(find.text('-3'), findsOneWidget);
    expect(find.text('18/07/2026'), findsOneWidget);
    expect(find.text('18/07/2026 15:30'), findsOneWidget);
    expect(find.byIcon(Symbols.login), findsOneWidget);
    expect(find.byIcon(Symbols.logout), findsOneWidget);
    expect(find.byIcon(Symbols.edit), findsOneWidget);
    expect(find.byIcon(Symbols.schedule), findsNWidgets(3));
  });

  testWidgets('opens product detail from inventory product list', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final ids = await _insertInventoryProduct(database);
    final router = _buildInventoryRouter(ids.inventoryId);

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Café molido'));
    await tester.pumpAndSettle();

    expect(find.text('Café molido'), findsAtLeastNWidgets(1));
    expect(find.text('Detalles'), findsOneWidget);
    expect(find.text('Operación'), findsOneWidget);
    expect(find.text('Transacciones'), findsOneWidget);

    await tester.tap(find.text('Detalles'));
    await tester.pumpAndSettle();

    expect(find.text('780000000001'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Bodega Central'), findsOneWidget);
    expect(find.text('Productos'), findsOneWidget);
    expect(find.text('Operación'), findsNothing);
  });

  testWidgets('edits product categories from product details', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final ids = await _insertInventoryProduct(database);
    final categoryId = await database
        .into(database.categories)
        .insert(CategoriesCompanion.insert(name: 'Bebidas', createdAt: '2026-07-04T10:30:00Z'));
    await database
        .into(database.productCategories)
        .insert(
          ProductCategoriesCompanion.insert(
            productId: ids.productId,
            categoryId: categoryId,
            createdAt: '2026-07-04T10:30:00Z',
          ),
        );

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: ProductDetailPage(inventoryId: ids.inventoryId, inventoryProductId: ids.inventoryProductId),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Detalles'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(InputChip, 'Bebidas'), findsOneWidget);
    tester.widget<InputChip>(find.widgetWithText(InputChip, 'Bebidas')).onDeleted!();
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('product-categories-input')), 'Comercio justo');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    final product = await ProductDao(database).fetchProductDetail(ids.inventoryProductId);
    expect(product?.categoryNames, ['Comercio justo']);
  });

  testWidgets('confirms before removing a product from the inventory', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final ids = await _insertInventoryProduct(database);
    final router = _buildInventoryRouter(ids.inventoryId);

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Café molido'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Detalles'));
    await tester.pumpAndSettle();

    final deleteButton = find.text('Eliminar producto');
    await tester.scrollUntilVisible(deleteButton, 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    final confirmationField = find.byKey(const ValueKey('delete-product-confirmation'));
    await tester.enterText(confirmationField, 'Producto equivocado');
    await tester.tap(find.text('Eliminar definitivamente'));
    await tester.pump();

    expect(find.text('El nombre ingresado no coincide'), findsOneWidget);

    await tester.enterText(confirmationField, 'Café molido');
    await tester.tap(find.text('Eliminar definitivamente'));
    await tester.pumpAndSettle();

    expect(find.text('Bodega Central'), findsOneWidget);
    expect(find.text('No hay productos en este inventario.'), findsOneWidget);
    final row = await database
        .customSelect(
          'SELECT deleted_at FROM inventory_products WHERE id = ?',
          variables: [Variable(ids.inventoryProductId)],
        )
        .getSingle();
    expect(row.readNullable<String>('deleted_at'), isNotNull);
  });

  testWidgets('creates stock movement from product operation tab', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final ids = await _insertInventoryProduct(database);

    await tester.pumpWidget(
      pumpInventoryApp(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: ProductDetailPage(inventoryId: ids.inventoryId, inventoryProductId: ids.inventoryProductId),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Operación'));
    await tester.pumpAndSettle();

    expect(find.text('-1'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('-10'), findsOneWidget);
    expect(find.text('+10'), findsOneWidget);
    expect(find.text('-100'), findsOneWidget);
    expect(find.text('+100'), findsOneWidget);

    final colorScheme = Theme.of(tester.element(find.text('-1'))).colorScheme;
    final decrementButton = tester.widget<OutlinedButton>(
      find.ancestor(of: find.text('-1'), matching: find.byType(OutlinedButton)),
    );
    final incrementButton = tester.widget<OutlinedButton>(
      find.ancestor(of: find.text('+1'), matching: find.byType(OutlinedButton)),
    );
    expect(decrementButton.style?.foregroundColor?.resolve({}), colorScheme.error);
    expect(incrementButton.style?.foregroundColor?.resolve({}), colorScheme.primary);

    await tester.tap(find.text('+10'));
    await tester.tap(find.text('-1'));
    final quantityField = tester.widget<TextFormField>(find.byType(TextFormField).first);
    expect(quantityField.controller?.text, '10');

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Transacciones'));
    await tester.pumpAndSettle();

    expect(find.text('Café molido'), findsAtLeastNWidgets(1));
    expect(find.text('+10'), findsOneWidget);
    expect(find.text('Entrada'), findsOneWidget);
    expect(find.byIcon(Symbols.login), findsOneWidget);
  });
}

GoRouter _buildInventoryRouter(int inventoryId) {
  return GoRouter(
    initialLocation: '/inventories/$inventoryId',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const InventoryHomePage()),
      GoRoute(
        path: '/inventories/:inventoryId',
        builder: (context, state) => InventoryDetailPage(inventoryId: int.parse(state.pathParameters['inventoryId']!)),
      ),
      GoRoute(
        path: '/inventories/:inventoryId/products/new',
        builder: (context, state) => CreateProductPage(inventoryId: int.parse(state.pathParameters['inventoryId']!)),
      ),
      GoRoute(
        path: '/inventories/:inventoryId/products/:inventoryProductId',
        builder: (context, state) => ProductDetailPage(
          inventoryId: int.parse(state.pathParameters['inventoryId']!),
          inventoryProductId: int.parse(state.pathParameters['inventoryProductId']!),
        ),
      ),
    ],
  );
}

Future<_InventoryProductIds> _insertInventoryProduct(AppDatabase database) async {
  final inventoryId = await database.customInsert('''
    INSERT INTO inventories (name, description, created_at, deleted_at)
    VALUES ('Bodega Central', NULL, '2026-07-04T10:30:00Z', NULL)
  ''', updates: const {});
  final productId = await database.customInsert('''
    INSERT INTO products (name, description, barcode, created_at, deleted_at)
    VALUES ('Café molido', 'Bolsa 250g', '780000000001', '2026-07-04T10:30:00Z', NULL)
  ''', updates: const {});
  final inventoryProductId = await database.customInsert('''
    INSERT INTO inventory_products (inventory_id, product_id, created_at, deleted_at)
    VALUES ($inventoryId, $productId, '2026-07-04T10:30:00Z', NULL)
  ''', updates: const {});

  return _InventoryProductIds(inventoryId: inventoryId, productId: productId, inventoryProductId: inventoryProductId);
}

class _InventoryProductIds {
  const _InventoryProductIds({required this.inventoryId, required this.productId, required this.inventoryProductId});

  final int inventoryId;
  final int productId;
  final int inventoryProductId;
}
