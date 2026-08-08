class ApiEndpoints {
  static const String baseUrl = "https://dummyjson.com";

  // **************************** Product Endpoints *********************************
  static String products(int limit, int skip) =>
      'products?limit=$limit&skip=$skip';
  static String searchProducts(String query) => 'products/search?q=$query';
  static String productDetail(int id) => 'products/$id';
}
