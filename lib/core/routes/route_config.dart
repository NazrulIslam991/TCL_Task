part of 'route_import_path.dart';

class AppRouter {
  static Route<dynamic> getRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case RouteName.productsScreen:
        return MaterialPageRoute(builder: (_) => ProductsScreen());
      // case RouteName.productDetailsScreen:
      //   final int productId = routeSettings.arguments as int;
      //   return MaterialPageRoute(
      //     builder: (_) => ProductDetailsScreen(productId: productId),
      //   );

      default:
        return unDefineRoute();
    }
  }

  static Route<dynamic> unDefineRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        // appBar: AppBar(title: Text(AppString.noRoute)),
        // body: Center(child: Text(AppString.noRoute)),
      ),
    );
  }
}
