import '../../../core/network/api_clients.dart';
import '../../../core/network/api_end_points.dart';
import '../../models/product_model.dart';

class ProductRemoteSource {
  final ApiClient apiClient;

  ProductRemoteSource({required this.apiClient});

  /// ***************************** get products with pagination ****************************
  Future<Map<String, dynamic>> getProducts({
    required int limit,
    required int skip,
  }) async {
    final response = await apiClient.getRequest(
      endpoints: ApiEndpoints.products(limit, skip),
    );
    if (response != null && response['products'] != null) {
      final List data = response['products'];
      final List<ProductModel> products = data
          .map((e) => ProductModel.fromJson(e))
          .toList();
      final int total = response['total'] ?? 0;
      final bool hasNextPage = (skip + limit) < total;

      return {'products': products, 'hasNextPage': hasNextPage};
    }
    return {'products': <ProductModel>[], 'hasNextPage': false};
  }

  /// ***************************** Search products  ****************************

  Future<List<ProductModel>> searchProducts(String query) async {
    final response = await apiClient.getRequest(
      endpoints: ApiEndpoints.searchProducts(query),
    );
    if (response != null && response['products'] != null) {
      final List data = response['products'];
      return data.map((e) => ProductModel.fromJson(e)).toList();
    }
    return [];
  }

  /// *****************************  Products Details ****************************

  Future<ProductModel> getProductDetails(int id) async {
    final response = await apiClient.getRequest(
      endpoints: ApiEndpoints.productDetail(id),
    );
    return ProductModel.fromJson(response);
  }
}
