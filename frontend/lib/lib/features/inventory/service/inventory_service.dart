import '../datasource/inventory_datasource.dart';
import '../models/product_model.dart';

class InventoryService {
  final InventoryDatasource _ds = InventoryDatasource();

  Future<List<ProductModel>> listProducts({
    String? query,
    String? category,
    bool archived = false,
  }) =>
      _ds.fetchProducts(query: query, category: category, archived: archived);

  Future<ProductModel> saveProduct(ProductModel product) =>
      product.id == null
          ? _ds.createProduct(product)
          : _ds.updateProduct(product.id!, product);

  Future<ProductModel> toggleFavorite(int id) => _ds.toggleFavorite(id);

  Future<void> archiveProduct(int id) => _ds.archiveProduct(id);

  Future<void> restoreProduct(int id) => _ds.restoreProduct(id);

  Future<void> deleteProduct(int id) => _ds.deleteProduct(id);
}
