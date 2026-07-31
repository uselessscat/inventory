import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory/data/repositories/providers.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum ImportExportMode { import, export }

class InventoryImportExportArgs {
  const InventoryImportExportArgs({required this.inventoryId, required this.mode});

  final int inventoryId;
  final ImportExportMode mode;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InventoryImportExportArgs && other.inventoryId == inventoryId && other.mode == mode;
  }

  @override
  int get hashCode => Object.hash(inventoryId, mode);
}

class ImportExportState {
  const ImportExportState({required this.logs});

  final List<String> logs;
}

final inventoryImportExportProvider = FutureProvider.family<ImportExportState, InventoryImportExportArgs>((
  ref,
  args,
) async {
  final repository = ref.watch(inventoryExportRepositoryProvider);

  if (args.mode == ImportExportMode.export) {
    final targetPath = await _generateExportPath(args.inventoryId);
    final result = await repository.exportInventory(inventoryId: args.inventoryId, targetPath: targetPath);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(targetPath)], text: t.inventory.importExport.shareSubject),
    );
    return ImportExportState(logs: result.logs);
  }

  final bytes = await _pickImportFile();
  if (bytes == null) {
    return ImportExportState(logs: [t.inventory.importExport.noFileSelected]);
  }

  final result = await repository.importInventory(inventoryId: args.inventoryId, bytes: bytes);
  return ImportExportState(logs: result.logs);
});

Future<String> _generateExportPath(int inventoryId) async {
  final directory = await getTemporaryDirectory();
  final timestamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-').split('.').first;
  return '${directory.path}/inventario_${inventoryId}_$timestamp.xlsx';
}

Future<List<int>?> _pickImportFile() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['xlsx'],
    withData: true,
  );

  if (result == null || result.files.isEmpty) {
    return null;
  }

  return result.files.single.bytes;
}
