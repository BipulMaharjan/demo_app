import 'package:project_demo/model/product_model.dart';

abstract class ProductRepo {
  // Add product
  Future<void> addProduct(ProductModel model);

  // Edit product
  Future<void> editProduct(ProductModel model);

  // Delete product
  Future<void> deleteProduct(String id);

  // Get one product
  Future<ProductModel> getProductById(String id);

  // Get all products
  Future<List<ProductModel>> getAllProduct();
}
