import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/products/domain/entities/product.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/products/presentation/pages/product_list_page.dart';
import 'app_routes.dart';
import 'route_not_found_page.dart';

/// Builds the application's router.
///
/// The router is the only place that knows about both screens. The screens
/// receive callbacks instead, so neither depends on go_router.
///
/// [initialLocation] lets tests start from a deep link.
GoRouter createAppRouter({String initialLocation = AppRoutes.products}) =>
    GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: AppRoutes.products,
          builder: (context, state) => ProductListPage(
            onProductSelected: (product) => context.push(
              AppRoutes.product(product.id),
              // Lets the details screen show the product on the first frame.
              extra: product,
            ),
          ),
          routes: [
            GoRoute(
              path: AppRoutes.productDetails,
              builder: (context, state) {
                final extra = state.extra;
                return ProductDetailPage(
                  productId: AppRoutes.parseProductId(
                    state.pathParameters[AppRoutes.productIdParam],
                  ),
                  preview: extra is Product ? extra : null,
                  onBack: () => _backToProducts(context),
                );
              },
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) =>
          RouteNotFoundPage(onBack: () => context.go(AppRoutes.products)),
    );

/// Pops back to the listing, which keeps its search and category, or goes
/// to a fresh listing when there is nothing to pop.
void _backToProducts(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.products);
  }
}
