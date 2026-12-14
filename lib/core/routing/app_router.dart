import 'package:go_router/go_router.dart';

import '../../features/products/presentation/pages/product_list_page.dart';
import 'app_routes.dart';

/// Builds the application's router.
GoRouter createAppRouter() => GoRouter(
  initialLocation: AppRoutes.products,
  routes: [
    GoRoute(
      path: AppRoutes.products,
      builder: (context, state) => ProductListPage(onProductSelected: (_) {}),
    ),
  ],
);
