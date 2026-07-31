import 'package:drift/drift.dart';
import 'package:inventory/data/local/database.dart';
import 'package:inventory/data/local/tables.dart';
import 'package:inventory/domain/product/create_product_input.dart';
import 'package:inventory/domain/product/delete_product_input.dart';
import 'package:inventory/domain/product/product_detail.dart';
import 'package:inventory/domain/product/update_product_input.dart';

part 'product_dao.g.dart';

@DriftAccessor(tables: [Categories, Products, ProductCategories, InventoryProducts])
class ProductDao extends DatabaseAccessor<AppDatabase> with _$ProductDaoMixin {
  ProductDao(super.attachedDatabase);

  Future<ProductDetail?> fetchProductDetail(int inventoryProductId) async {
    final query =
        select(inventoryProducts).join([innerJoin(products, products.id.equalsExp(inventoryProducts.productId))])
          ..where(
            inventoryProducts.id.equals(inventoryProductId) &
                inventoryProducts.deletedAt.isNull() &
                products.deletedAt.isNull(),
          )
          ..limit(1);
    final row = await query.getSingleOrNull();

    if (row == null) {
      return null;
    }

    final inventoryProduct = row.readTable(inventoryProducts);
    final product = row.readTable(products);
    final categoriesQuery =
        select(categories).join([innerJoin(productCategories, productCategories.categoryId.equalsExp(categories.id))])
          ..where(
            productCategories.productId.equals(product.id) &
                productCategories.deletedAt.isNull() &
                categories.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.asc(categories.name)]);
    final categoryRows = await categoriesQuery.get();

    return ProductDetail(
      inventoryProductId: inventoryProduct.id,
      productId: product.id,
      name: product.name,
      description: product.description,
      barcode: product.barcode,
      categoryNames: categoryRows.map((row) => row.readTable(categories).name).toList(growable: false),
    );
  }

  Future<int> createProduct(CreateProductInput input, String createdAt) {
    return into(products).insert(
      ProductsCompanion.insert(
        name: input.name,
        description: Value(input.description),
        barcode: Value(input.barcode),
        createdAt: createdAt,
      ),
    );
  }

  Future<void> deleteInventoryProduct(DeleteProductInput input) async {
    final statement = update(inventoryProducts)
      ..where((table) => table.id.equals(input.inventoryProductId) & table.deletedAt.isNull());

    await statement.write(InventoryProductsCompanion(deletedAt: Value(DateTime.now().toUtc().toIso8601String())));
  }

  Future<int> findOrCreateCategory({required String name, required String createdAt}) async {
    final query = select(categories)
      ..where((table) => table.name.lower().equals(name.toLowerCase()) & table.deletedAt.isNull())
      ..limit(1);
    final existingCategory = await query.getSingleOrNull();

    if (existingCategory != null) {
      return existingCategory.id;
    }

    return into(categories).insert(CategoriesCompanion.insert(name: name, createdAt: createdAt));
  }

  Future<void> attachCategoryToProduct({required int productId, required int categoryId, required String createdAt}) {
    return into(
      productCategories,
    ).insert(ProductCategoriesCompanion.insert(productId: productId, categoryId: categoryId, createdAt: createdAt));
  }

  Future<void> softDeleteProductCategories({required int productId, required String deletedAt}) async {
    final statement = update(productCategories)
      ..where((table) => table.productId.equals(productId) & table.deletedAt.isNull());

    await statement.write(ProductCategoriesCompanion(deletedAt: Value(deletedAt)));
  }

  Future<void> updateProduct(UpdateProductInput input) async {
    final statement = update(products)..where((table) => table.id.equals(input.productId) & table.deletedAt.isNull());

    await statement.write(
      ProductsCompanion(name: Value(input.name), description: Value(input.description), barcode: Value(input.barcode)),
    );
  }

  Future<Product?> findProductByName(String name) async {
    return (select(products)
          ..where((table) => table.name.lower().equals(name.toLowerCase()) & table.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> updateOrCreateProduct({
    required String name,
    String? description,
    String? barcode,
    required String createdAt,
  }) async {
    final existing = await findProductByName(name);
    if (existing != null) {
      await (update(products)..where((table) => table.id.equals(existing.id))).write(
        ProductsCompanion(name: Value(name), description: Value(description), barcode: Value(barcode)),
      );
      return existing.id;
    }

    return into(products).insert(
      ProductsCompanion.insert(
        name: name,
        description: Value(description),
        barcode: Value(barcode),
        createdAt: createdAt,
      ),
    );
  }

  Future<int> findOrAttachInventoryProduct({
    required int inventoryId,
    required int productId,
    required String createdAt,
  }) async {
    final existing =
        await (select(inventoryProducts)
              ..where(
                (table) =>
                    table.inventoryId.equals(inventoryId) &
                    table.productId.equals(productId) &
                    table.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();

    if (existing != null) {
      return existing.id;
    }

    return into(
      inventoryProducts,
    ).insert(InventoryProductsCompanion.insert(inventoryId: inventoryId, productId: productId, createdAt: createdAt));
  }
}
