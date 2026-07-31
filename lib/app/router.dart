import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/presentation/barcode_scanner/barcode_scanner_page.dart';
import 'package:inventory/presentation/create_inventory/create_inventory_page.dart';
import 'package:inventory/presentation/create_product/create_product_page.dart';
import 'package:inventory/presentation/inventory_detail/inventory_detail_page.dart';
import 'package:inventory/presentation/inventory_home/inventory_home_page.dart';
import 'package:inventory/presentation/inventory_import_export/inventory_import_export_controller.dart';
import 'package:inventory/presentation/inventory_import_export/inventory_import_export_page.dart';
import 'package:inventory/presentation/product_detail/product_detail_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const InventoryHomePage()),
      GoRoute(path: '/barcode-scanner', builder: (context, state) => const BarcodeScannerPage()),
      GoRoute(path: '/inventories/new', builder: (context, state) => const CreateInventoryPage()),
      GoRoute(
        path: '/inventories/:inventoryId/products/new',
        builder: (context, state) {
          final inventoryId = int.parse(state.pathParameters['inventoryId']!);
          return CreateProductPage(inventoryId: inventoryId);
        },
      ),
      GoRoute(
        path: '/inventories/:inventoryId',
        builder: (context, state) {
          final inventoryId = int.parse(state.pathParameters['inventoryId']!);
          return InventoryDetailPage(inventoryId: inventoryId);
        },
      ),
      GoRoute(
        path: '/inventories/:inventoryId/products/:inventoryProductId',
        builder: (context, state) {
          final inventoryId = int.parse(state.pathParameters['inventoryId']!);
          final inventoryProductId = int.parse(state.pathParameters['inventoryProductId']!);
          return ProductDetailPage(inventoryId: inventoryId, inventoryProductId: inventoryProductId);
        },
      ),
      GoRoute(
        path: '/inventories/:inventoryId/import',
        builder: (context, state) {
          final inventoryId = int.parse(state.pathParameters['inventoryId']!);
          return InventoryImportExportPage(inventoryId: inventoryId, mode: ImportExportMode.import);
        },
      ),
      GoRoute(
        path: '/inventories/:inventoryId/export',
        builder: (context, state) {
          final inventoryId = int.parse(state.pathParameters['inventoryId']!);
          return InventoryImportExportPage(inventoryId: inventoryId, mode: ImportExportMode.export);
        },
      ),
    ],
  );
});
