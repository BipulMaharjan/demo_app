import 'package:flutter/material.dart';
import 'package:project_demo/repository/product_repo.dart';
import 'package:project_demo/model/product_model.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepo _productRepo;

  ProductViewModel({required this._productRepo});

  // Loading
  bool _loading = false;
  bool get loading => _loading;

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  // Error
  String? _error;
  String? get error => _error;

  void setError(String? value) {
    _error = value;
    notifyListeners();
  }

  // Single Product
  ProductModel? _product;
  ProductModel? get product => _product;

  // All Products
  List<ProductModel>? _allProducts;
  List<ProductModel>? get allProducts => _allProducts;

  // GET PRODUCT BY ID
  Future<void> getProductById(String id) async {
    setLoading(true);
    setError(null);

    try {
      final data = await _productRepo.getProductById(id);
      _product = data;
    } catch (e) {
      setError(e.toString());
      _product = null;
    } finally {
      setLoading(false);
    }
  }

  // GET ALL PRODUCTS
  Future<void> getAllProduct() async {
    setLoading(true);
    setError(null);

    try {
      final data = await _productRepo.getAllProduct();
      _allProducts = data;
    } catch (e) {
      setError(e.toString());
      _allProducts = null;
    } finally {
      setLoading(false);
    }
  }

  // ADD PRODUCT
  Future<bool> addProduct(ProductModel model) async {
    setLoading(true);
    setError(null);

    try {
      // Save product in Firestore
      await _productRepo.addProduct(model);

      // Refresh product list
      final data = await _productRepo.getAllProduct();
      _allProducts = data;

      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  // EDIT PRODUCT
  Future<bool> editProduct(ProductModel model) async {
    setLoading(true);
    setError(null);

    try {
      await _productRepo.editProduct(model);

      final data = await _productRepo.getAllProduct();
      _allProducts = data;

      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  // DELETE PRODUCT
  Future<bool> deleteProduct(String id) async {
    setLoading(true);
    setError(null);

    try {
      await _productRepo.deleteProduct(id);

      final data = await _productRepo.getAllProduct();
      _allProducts = data;

      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }
}
