import '../models/product_model.dart';
import '../sources/remote/product_remote_source.dart';

class ProductRepository {
  final ProductRemoteSource remoteSource;

  ProductRepository({required this.remoteSource});

  Future<Map<String, dynamic>> getProducts({
    required int limit,
    required int skip,
  }) async {
    return await remoteSource.getProducts(limit: limit, skip: skip);
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    return await remoteSource.searchProducts(query);
  }

  Future<ProductModel> getProductDetails(int id) async {
    return await remoteSource.getProductDetails(id);
  }
}
