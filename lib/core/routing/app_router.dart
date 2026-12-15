import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/domain/entities/customer.dart';
import '../../features/account/presentation/bloc/account_session/account_session_cubit.dart';
import '../../features/account/presentation/pages/account_page.dart';
import '../../features/account/presentation/widgets/account_button.dart';
import '../../features/orders/domain/entities/order.dart';
import '../../features/orders/presentation/bloc/cart/cart_cubit.dart';
import '../../features/orders/presentation/pages/cart_page.dart';
import '../../features/orders/presentation/pages/checkout_page.dart';
import '../../features/orders/presentation/pages/my_orders_page.dart';
import '../../features/orders/presentation/widgets/cart_button.dart';
import '../../features/products/domain/entities/product.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/products/presentation/pages/product_list_page.dart';
import '../l10n/l10n.dart';
import 'app_routes.dart';
import 'route_not_found_page.dart';

/// Builds the application's router.
///
/// The router is the only place that knows about every screen. The screens
/// receive callbacks instead, so none depends on go_router, and features
/// don't depend on each other: the products feature knows nothing of the
/// cart, and the cart nothing of accounts.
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
            headerAction: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CartButton(onPressed: () => context.push(AppRoutes.cart)),
                AccountButton(onPressed: () => context.push(AppRoutes.account)),
              ],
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
                  onBack: () => _back(context),
                  bottomBarBuilder: (product) => AddToCartBar(
                    productId: product.id,
                    onAdd: () => context.read<CartCubit>().add(product),
                    onViewCart: () => context.push(AppRoutes.cart),
                  ),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.account,
          builder: (context, state) => AccountPage(
            onBack: () => _back(context),
            onSignedIn: (customer) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.signedInAs(customer.displayLabel)),
                ),
              );
              _back(context);
            },
            onViewOrders: () => context.push(AppRoutes.orders),
          ),
        ),
        GoRoute(
          path: AppRoutes.cart,
          builder: (context, state) => _WithCustomer(
            builder: (context, customer) => CartPage(
              onBack: () => _back(context),
              canCheckout: customer != null,
              onCheckout: () => context.push(
                customer != null ? AppRoutes.checkout : AppRoutes.account,
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (context, state) => _WithCustomer(
            builder: (context, customer) => customer == null
                // Signing in here rebuilds this route as the checkout.
                ? AccountPage(onBack: () => _back(context), onSignedIn: (_) {})
                : CheckoutPage(
                    customer: customer,
                    onBack: () => _back(context),
                    onViewOrders: (order) => _showPlacedOrder(context, order),
                    onContinueShopping: () => context.go(AppRoutes.products),
                  ),
          ),
        ),
        GoRoute(
          path: AppRoutes.orders,
          builder: (context, state) => _WithCustomer(
            builder: (context, customer) => MyOrdersPage(
              customer: customer,
              onBack: () => _back(context),
              onOrderSelected: (order) =>
                  context.push(AppRoutes.order(order.id), extra: order),
              onSignIn: () => context.push(AppRoutes.account),
            ),
          ),
          routes: [
            GoRoute(
              path: AppRoutes.orderDetails,
              builder: (context, state) {
                final extra = state.extra;
                return _WithCustomer(
                  builder: (context, customer) => MyOrderDetailPage(
                    customer: customer,
                    orderId: state.pathParameters[AppRoutes.orderIdParam] ?? '',
                    preview: extra is Order ? extra : null,
                    onBack: () => _back(context),
                  ),
                );
              },
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) =>
          RouteNotFoundPage(onBack: () => context.go(AppRoutes.products)),
    );

/// After checkout, replaces the cart and checkout with the new order. The
/// order route is nested under the history, so Back leads there, then to
/// the listing.
void _showPlacedOrder(BuildContext context, Order order) =>
    context.go(AppRoutes.order(order.id), extra: order);

/// Pops back to the previous screen, which keeps its state, or goes to a
/// fresh listing when there is nothing to pop.
void _back(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.products);
  }
}

/// Builds with the signed-in shopper, or `null` when signed out, and shows
/// a spinner while the stored session is being restored, so a deep link
/// never flashes "signed out" first.
class _WithCustomer extends StatelessWidget {
  const _WithCustomer({required this.builder});

  final Widget Function(BuildContext context, Customer? customer) builder;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AccountSessionCubit, AccountSessionState>(
        builder: (context, state) => switch (state) {
          AccountRestoring() => Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                semanticsLabel: context.l10n.accountWorking,
              ),
            ),
          ),
          AccountSignedIn(:final customer) => builder(context, customer),
          AccountSignedOut() => builder(context, null),
        },
      );
}
