import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_demo/model/product_model.dart';
import 'package:project_demo/repository/product_repo.dart';

class ProductRepoImpl implements ProductRepo {
  final FirebaseFirestore firestore;

  ProductRepoImpl({FirebaseFirestore? firestore})
      : firestore = firestore ?? FirebaseFirestore.instance;

  // Add product
  @override
  Future<void> addProduct(ProductModel model) async {
    final id = firestore.collection("product").doc().id;

    model.id = id;

    await firestore
        .collection("product")
        .doc(id)
        .set(model.toMap());
  }

  // Edit product
  @override
  Future<void> editProduct(ProductModel model) async {
    await firestore
        .collection("product")
        .doc(model.id)
        .update(model.toMap());
  }

  // Delete product
  @override
  Future<void> deleteProduct(String id) async {
    await firestore
        .collection("product")
        .doc(id)
        .delete();
  }

  // Get product by ID
  @override
  Future<ProductModel> getProductById(String id) async {
    final response = await firestore
        .collection("product")
        .doc(id)
        .get();

    if (!response.exists || response.data() == null) {
      throw Exception("Product not found");
    }

    return ProductModel.fromMap(response.data()!);
  }

  // Get all products
  @override
  Future<List<ProductModel>> getAllProduct() async {
    final response = await firestore
        .collection("product")
        .get();

    List<ProductModel> allProducts = [];

    for (int i = 0; i < response.docs.length; i++) {
      allProducts.add(
        ProductModel.fromMap(response.docs[i].data()),
      );
    }

    return allProducts;
  }
}
