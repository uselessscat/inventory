import 'package:excel_plus/excel_plus.dart';
import 'package:inventory/domain/stock/inventory_product_summary.dart';
import 'package:inventory/domain/stock/stock_movement.dart';
import 'package:inventory/gen/strings.g.dart';

const _categorySeparator = ',';

class InventoryExcelExportData {
  const InventoryExcelExportData({required this.products, required this.movements});

  final List<InventoryProductSummary> products;
  final List<StockMovement> movements;
}

class InventoryExcelImportData {
  const InventoryExcelImportData({
    required this.products,
    required this.movements,
    required this.logs,
    required this.hasErrors,
  });

  final List<ImportedProduct> products;
  final List<ImportedMovement> movements;
  final List<String> logs;
  final bool hasErrors;
}

class ImportedProduct {
  const ImportedProduct({
    required this.name,
    this.description,
    this.barcode,
    required this.categoryNames,
    required this.rowIndex,
  });

  final String name;
  final String? description;
  final String? barcode;
  final List<String> categoryNames;
  final int rowIndex;
}

class ImportedMovement {
  const ImportedMovement({
    required this.productName,
    required this.type,
    required this.quantityDelta,
    this.note,
    this.occurredAt,
    required this.rowIndex,
  });

  final String productName;
  final String type;
  final double quantityDelta;
  final String? note;
  final DateTime? occurredAt;
  final int rowIndex;
}

class InventoryExcelAdapter {
  const InventoryExcelAdapter();

  List<int> export(InventoryExcelExportData data) {
    final excel = Excel.createExcel();
    excel.rename(excel.tables.keys.first, t.inventory.excel.productsSheetName);

    final productsSheet = excel[t.inventory.excel.productsSheetName];
    _writeHeader(productsSheet, t.inventory.excel.productHeaders);
    for (var i = 0; i < data.products.length; i++) {
      _writeProductRow(productsSheet, i + 2, data.products[i]);
    }
    _autoFitColumns(productsSheet, t.inventory.excel.productHeaders.length);

    final movementsSheet = excel[t.inventory.excel.movementsSheetName];
    _writeHeader(movementsSheet, t.inventory.excel.movementHeaders);
    for (var i = 0; i < data.movements.length; i++) {
      _writeMovementRow(movementsSheet, i + 2, data.movements[i]);
    }
    _autoFitColumns(movementsSheet, t.inventory.excel.movementHeaders.length);

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError(t.inventory.excel.exportError);
    }
    return bytes;
  }

  InventoryExcelImportData import(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);
    final logs = <String>[];
    var hasErrors = false;

    final sheetNames = excel.tables.keys.toList();
    final productsSheet = _findSheet(sheetNames, t.inventory.excel.productsSheetName);
    final movementsSheet = _findSheet(sheetNames, t.inventory.excel.movementsSheetName);

    if (productsSheet == null) {
      logs.add(t.inventory.excel.productsSheetNotFound(name: t.inventory.excel.productsSheetName));
      hasErrors = true;
    }
    if (movementsSheet == null) {
      logs.add(t.inventory.excel.movementsSheetNotFound(name: t.inventory.excel.movementsSheetName));
      hasErrors = true;
    }

    final products = <ImportedProduct>[];
    final movements = <ImportedMovement>[];

    if (productsSheet != null) {
      final rows = excel[productsSheet].rows;
      final parsed = _parseProducts(rows, logs);
      products.addAll(parsed);
    }

    if (movementsSheet != null) {
      final rows = excel[movementsSheet].rows;
      final parsed = _parseMovements(rows, logs);
      movements.addAll(parsed);
    }

    if (products.isEmpty && movements.isEmpty) {
      hasErrors = true;
      logs.add(t.inventory.excel.noProductsOrMovements);
    }

    return InventoryExcelImportData(products: products, movements: movements, logs: logs, hasErrors: hasErrors);
  }

  void _writeHeader(Sheet sheet, List<String> headers) {
    for (var i = 0; i < headers.length; i++) {
      sheet.updateCell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0), TextCellValue(headers[i]));
    }
  }

  void _writeProductRow(Sheet sheet, int rowIndex, InventoryProductSummary product) {
    final categories = product.categoryNames.join(_categorySeparator);
    _writeTextCell(sheet, rowIndex, 0, product.name);
    _writeTextCell(sheet, rowIndex, 1, product.description);
    _writeTextCell(sheet, rowIndex, 2, product.barcode);
    _writeTextCell(sheet, rowIndex, 3, categories.isEmpty ? null : categories);
  }

  void _writeMovementRow(Sheet sheet, int rowIndex, StockMovement movement) {
    _writeTextCell(sheet, rowIndex, 0, movement.productName);
    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
      TextCellValue(movement.type.value),
    );
    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex),
      DoubleCellValue(movement.quantityDelta),
    );
    _writeTextCell(sheet, rowIndex, 3, movement.note);
    _writeTextCell(sheet, rowIndex, 4, movement.occurredAt.toUtc().toIso8601String());
  }

  void _writeTextCell(Sheet sheet, int rowIndex, int columnIndex, String? value) {
    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: columnIndex, rowIndex: rowIndex),
      value == null || value.isEmpty ? TextCellValue('') : TextCellValue(value),
    );
  }

  void _autoFitColumns(Sheet sheet, int columnCount) {
    for (var i = 0; i < columnCount; i++) {
      sheet.setColumnAutoFit(i);
    }
  }

  String? _findSheet(List<String> sheetNames, String target) {
    final normalizedTarget = target.toLowerCase();
    for (final name in sheetNames) {
      if (name.toLowerCase() == normalizedTarget) {
        return name;
      }
    }
    if (sheetNames.isNotEmpty && target == t.inventory.excel.productsSheetName) {
      return sheetNames.first;
    }
    if (sheetNames.length > 1 && target == t.inventory.excel.movementsSheetName) {
      return sheetNames[1];
    }
    return null;
  }

  List<ImportedProduct> _parseProducts(List<List<Data?>> rows, List<String> logs) {
    final products = <ImportedProduct>[];
    if (rows.length <= 1) {
      logs.add(t.inventory.excel.productsSheetEmpty(name: t.inventory.excel.productsSheetName));
      return products;
    }

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      final rowNumber = i + 1;
      final name = _readString(row, 0)?.trim() ?? '';

      if (name.isEmpty) {
        logs.add(t.inventory.excel.productRowMissingName(row: rowNumber, sheet: t.inventory.excel.productsSheetName));
        continue;
      }

      final description = _readString(row, 1)?.trim();
      final barcode = _readString(row, 2)?.trim();
      final rawCategories = _readString(row, 3) ?? '';
      final categoryNames = _splitCategories(rawCategories);

      if (categoryNames.any((category) => category.contains(_categorySeparator))) {
        logs.add(
          t.inventory.excel.categoryCommaError(
            row: rowNumber,
            sheet: t.inventory.excel.productsSheetName,
            separator: _categorySeparator,
          ),
        );
        continue;
      }

      products.add(
        ImportedProduct(
          name: name,
          description: _nullIfEmpty(description),
          barcode: _nullIfEmpty(barcode),
          categoryNames: categoryNames,
          rowIndex: rowNumber,
        ),
      );
    }

    return products;
  }

  List<ImportedMovement> _parseMovements(List<List<Data?>> rows, List<String> logs) {
    final movements = <ImportedMovement>[];
    if (rows.length <= 1) {
      logs.add(t.inventory.excel.movementsSheetEmpty(name: t.inventory.excel.movementsSheetName));
      return movements;
    }

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      final rowNumber = i + 1;
      final productName = _readString(row, 0)?.trim() ?? '';
      final type = _readString(row, 1)?.trim().toLowerCase() ?? '';
      final quantity = _readDouble(row, 2);
      final note = _readString(row, 3)?.trim();
      final occurredAt = _readDateTime(row, 4);

      if (productName.isEmpty) {
        logs.add(
          t.inventory.excel.movementRowMissingProduct(row: rowNumber, sheet: t.inventory.excel.movementsSheetName),
        );
        continue;
      }

      if (!const {'in', 'out', 'adjustment'}.contains(type)) {
        logs.add(
          t.inventory.excel.movementRowInvalidType(
            row: rowNumber,
            sheet: t.inventory.excel.movementsSheetName,
            type: type,
          ),
        );
        continue;
      }

      if (quantity == null) {
        logs.add(
          t.inventory.excel.movementRowInvalidQuantity(row: rowNumber, sheet: t.inventory.excel.movementsSheetName),
        );
        continue;
      }

      movements.add(
        ImportedMovement(
          productName: productName,
          type: type,
          quantityDelta: quantity,
          note: _nullIfEmpty(note),
          occurredAt: occurredAt,
          rowIndex: rowNumber,
        ),
      );
    }

    return movements;
  }

  List<String> _splitCategories(String value) {
    return value
        .split(_categorySeparator)
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
  }

  String? _readString(List<Data?> row, int columnIndex) {
    if (columnIndex >= row.length) return null;
    final cell = row[columnIndex];
    if (cell == null || cell.value == null) return null;
    return cell.value.toString();
  }

  double? _readDouble(List<Data?> row, int columnIndex) {
    if (columnIndex >= row.length) return null;
    final cell = row[columnIndex];
    if (cell == null || cell.value == null) return null;
    final value = cell.value;
    if (value is DoubleCellValue) return value.value;
    if (value is IntCellValue) return value.value.toDouble();
    if (value is TextCellValue) {
      final text = value.value.text?.trim().replaceAll(',', '.');
      if (text == null || text.isEmpty) return null;
      return double.tryParse(text);
    }
    return double.tryParse(value.toString());
  }

  DateTime? _readDateTime(List<Data?> row, int columnIndex) {
    if (columnIndex >= row.length) return null;
    final cell = row[columnIndex];
    if (cell == null || cell.value == null) return null;
    final value = cell.value;
    if (value is DateCellValue) return value.asDateTimeLocal();
    if (value is DateTimeCellValue) return value.asDateTimeLocal();
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    try {
      return DateTime.parse(text);
    } on FormatException {
      return null;
    }
  }

  String? _nullIfEmpty(String? value) {
    if (value == null || value.isEmpty) return null;
    return value;
  }
}
