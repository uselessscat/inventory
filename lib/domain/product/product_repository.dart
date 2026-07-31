import 'package:inventory/domain/product/create_product_input.dart';
import 'package:inventory/domain/product/delete_product_input.dart';
import 'package:inventory/domain/product/product_detail.dart';
import 'package:inventory/domain/product/update_product_input.dart';

abstract class ProductRepository {
  Future<ProductDetail?> fetchProductDetail(int inventoryProductId);

  Future<void> createProduct(CreateProductInput input);

  Future<void> deleteProduct(DeleteProductInput input);

  Future<void> updateProduct(UpdateProductInput input);
}
