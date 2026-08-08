import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/api_clients.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/sources/remote/product_remote_source.dart';

/// ************************* StateNotifier Provider *****************************
final productProvider =
    StateNotifierProvider<ProductNotifier, ProductStateModel>((ref) {
      return ProductNotifier(
        repository: ProductRepository(
          remoteSource: ProductRemoteSource(apiClient: ApiClient()),
        ),
      );
    });

/// **************************** provider class *********************************
class ProductNotifier extends StateNotifier<ProductStateModel> {
  final ProductRepository repository;

  static const int limit = 10;

  ProductNotifier({required this.repository}) : super(ProductStateModel());

  /// ********************** Get Products with Pagination *******************************
  Future<void> getProducts({bool isRefresh = false}) async {
    if (!isRefresh && (state.isLoadMore || !state.hasNextPage)) return;

    if (isRefresh) {
      state = state.copyWith(
        isLoading: true,
        currentPage: 0,
        hasNextPage: true,
        products: [],
        errorMessage: null,
      );
    } else {
      state = state.copyWith(isLoadMore: true, errorMessage: null);
    }

    final int skip = state.currentPage * limit;

    try {
      final response = await repository.getProducts(limit: limit, skip: skip);

      final List<ProductModel> newProducts = response['products'];
      final bool hasNext = response['hasNextPage'];

      state = state.copyWith(
        isLoading: false,
        isLoadMore: false,
        products: isRefresh ? newProducts : [...state.products, ...newProducts],
        currentPage: state.currentPage + 1,
        hasNextPage: hasNext,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoadMore: false,
        errorMessage: "Failed to load products: ${e.toString()}",
      );
    }
  }

  /// ********************** Search Products *******************************
  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      getProducts(isRefresh: true);
      return;
    }
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      hasNextPage: false,
    );
    try {
      final response = await repository.searchProducts(query);
      state = state.copyWith(products: response, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: "Failed to search products: ${e.toString()}",
      );
    }
  }

  /// ********************** Get Product Details *******************************
  Future<void> getProductDetails(int id) async {
    state = state.copyWith(
      isLoading: true,
      productDetails: null,
      errorMessage: null,
    );
    try {
      final details = await repository.getProductDetails(id);
      state = state.copyWith(productDetails: details, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: "Failed to load product details: ${e.toString()}",
      );
    }
  }
}

/// *************************** State Model *****************************
class ProductStateModel {
  final bool isLoading;
  final bool isLoadMore;
  final List<ProductModel> products;
  final ProductModel? productDetails;
  final String? errorMessage;
  final int currentPage;
  final bool hasNextPage;

  ProductStateModel({
    this.isLoading = false,
    this.isLoadMore = false,
    this.products = const [],
    this.productDetails,
    this.errorMessage,
    this.currentPage = 0,
    this.hasNextPage = true,
  });

  ProductStateModel copyWith({
    bool? isLoading,
    bool? isLoadMore,
    List<ProductModel>? products,
    ProductModel? productDetails,
    String? errorMessage,
    int? currentPage,
    bool? hasNextPage,
  }) {
    return ProductStateModel(
      isLoading: isLoading ?? this.isLoading,
      isLoadMore: isLoadMore ?? this.isLoadMore,
      products: products ?? this.products,
      productDetails: productDetails ?? this.productDetails,
      errorMessage: errorMessage ?? this.errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasNextPage: hasNextPage ?? this.hasNextPage,
    );
  }
}
