import 'package:erp_flutter/data/models/product.dart';
import 'package:erp_flutter/data/repositories/product_repository.dart';
import 'package:flutter/foundation.dart';

class ProductController extends ChangeNotifier {
  ProductController(this._repository);

  final ProductRepository _repository;

  List<Product> products = [];
  bool isLoading = false;
  String? error;

  Future<void> loadProducts() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      products = await _repository.list();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createProduct(Product product) async {
    try {
      final created = await _repository.create(product);
      products.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(int id, Product product) async {
    try {
      final updated = await _repository.update(id, product);
      final idx = products.indexWhere((p) => p.id == id);
      if (idx >= 0) products[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      await _repository.delete(id);
      products.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Total nilai stok: sum(hargaJual * stok)
  double get totalNilaiStok =>
      products.fold(0.0, (sum, p) => sum + p.hargaJual * p.stok);

  int get totalStok => products.fold(0, (sum, p) => sum + p.stok);
}
