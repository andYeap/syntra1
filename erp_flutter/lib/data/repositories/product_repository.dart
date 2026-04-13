import 'package:erp_flutter/data/models/product.dart';
import 'package:erp_flutter/data/services/api_client.dart';

class ProductRepository {
  ProductRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  Future<List<Product>> list() async {
    final data = await _api.get('/products') as List<dynamic>;
    return data.cast<Map<String, dynamic>>().map(Product.fromJson).toList();
  }

  Future<Product> create(Product product) async {
    final data =
        await _api.post('/products', body: product.toRequestJson())
            as Map<String, dynamic>;
    return Product.fromJson(data);
  }

  Future<Product> update(int id, Product product) async {
    final data =
        await _api.put('/products/$id', body: product.toRequestJson())
            as Map<String, dynamic>;
    return Product.fromJson(data);
  }

  Future<void> delete(int id) async {
    await _api.delete('/products/$id');
  }
}
