class ImportExportResult {
  const ImportExportResult({required this.logs});

  final List<String> logs;
}

abstract class InventoryExportRepository {
  Future<ImportExportResult> exportInventory({required int inventoryId, required String targetPath});

  Future<ImportExportResult> importInventory({required int inventoryId, required List<int> bytes});
}
