import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../models/product_model.dart';

class InventoryDatasource {
  static const String _productsBase = '${ApiConfig.baseUrl}/api/inventory/products';

  Future<List<ProductModel>> fetchProducts({
    String? query,
    String? category,
    bool archived = false,
  }) async {
    final params = <String, String>{};
    if (query != null && query.trim().isNotEmpty) params['q'] = query.trim();
    if (category != null && category.trim().isNotEmpty && category != 'All') {
      params['category'] = category.trim();
    }
    if (archived) params['archived'] = 'true';

    final uri = Uri.parse(_productsBase)
        .replace(queryParameters: params.isEmpty ? null : params);
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Failed to load products (${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ProductModel> createProduct(ProductModel product) async {
    final res = await http.post(
      Uri.parse(_productsBase),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to create product (${res.statusCode})');
    }
    return ProductModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<ProductModel> updateProduct(int id, ProductModel product) async {
    final res = await http.put(
      Uri.parse('$_productsBase/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to update product (${res.statusCode})');
    }
    return ProductModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<ProductModel> toggleFavorite(int id) async {
    final res = await http.put(Uri.parse('$_productsBase/$id/favorite'));
    if (res.statusCode != 200) {
      throw Exception('Failed to update favorite (${res.statusCode})');
    }
    return ProductModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> archiveProduct(int id) async {
    final res = await http.put(Uri.parse('$_productsBase/$id/archive'));
    if (res.statusCode != 200) {
      throw Exception('Failed to archive product (${res.statusCode})');
    }
  }

  Future<void> restoreProduct(int id) async {
    final res = await http.put(Uri.parse('$_productsBase/$id/restore'));
    if (res.statusCode != 200) {
      throw Exception('Failed to restore product (${res.statusCode})');
    }
  }

  Future<void> deleteProduct(int id) async {
    final res = await http.delete(Uri.parse('$_productsBase/$id'));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Failed to delete product (${res.statusCode})');
    }
  }
}
