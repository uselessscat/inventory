import 'package:inventory/data/local/daos/product_dao.dart';
import 'package:inventory/data/local/daos/stock_dao.dart';
import 'package:inventory/data/local/database.dart';
import 'package:inventory/domain/product/create_product_input.dart';
import 'package:inventory/domain/product/delete_product_input.dart';
import 'package:inventory/domain/product/product_detail.dart';
import 'package:inventory/domain/product/product_repository.dart';
import 'package:inventory/domain/product/update_product_input.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({required this._database, required this._productDao, required this._stockDao});

  final AppDatabase _database;
  final ProductDao _productDao;
  final StockDao _stockDao;

  @override
  Future<ProductDetail?> fetchProductDetail(int inventoryProductId) {
    return _productDao.fetchProductDetail(inventoryProductId);
  }

  @override
  Future<void> createProduct(CreateProductInput input) async {
    await _database.transaction(() async {
      final now = DateTime.now().toUtc().toIso8601String();
      final productId = await _productDao.createProduct(input, now);
      for (final categoryName in input.categoryNames) {
        final categoryId = await _productDao.findOrCreateCategory(name: categoryName, createdAt: now);
        await _productDao.attachCategoryToProduct(productId: productId, categoryId: categoryId, createdAt: now);
      }
      await _stockDao.attachProductToInventory(inventoryId: input.inventoryId, productId: productId, createdAt: now);
    });
  }

  @override
  Future<void> deleteProduct(DeleteProductInput input) {
    return _productDao.deleteInventoryProduct(input);
  }

  @override
  Future<void> updateProduct(UpdateProductInput input) async {
    await _database.transaction(() async {
      final now = DateTime.now().toUtc().toIso8601String();
      await _productDao.updateProduct(input);
      await _productDao.softDeleteProductCategories(productId: input.productId, deletedAt: now);
      for (final categoryName in input.categoryNames) {
        final categoryId = await _productDao.findOrCreateCategory(name: categoryName, createdAt: now);
        await _productDao.attachCategoryToProduct(productId: input.productId, categoryId: categoryId, createdAt: now);
      }
    });
  }
}
