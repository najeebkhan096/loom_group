import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/backend_capabilities.dart';
import '../../core/routing/app_routes.dart';
import '../../core/routing/route_not_found_page.dart';
import '../../core/routing/unsaved_changes_guard.dart';
import '../../features/admin_auth/presentation/bloc/admin_session/admin_session_cubit.dart';
import '../../features/admin_auth/presentation/pages/sign_in_page.dart';
import '../../features/catalogue_admin/presentation/pages/admin_products_page.dart';
import '../../features/catalogue_admin/presentation/pages/dashboard_page.dart';
import '../../features/catalogue_admin/presentation/pages/product_form_page.dart';
import '../../features/order_admin/presentation/pages/admin_order_detail_page.dart';
import '../../features/order_admin/presentation/pages/admin_orders_page.dart';
import '../../features/orders/domain/entities/order.dart';
import '../widgets/admin_shell.dart';
import 'admin_redirect.dart';
import 'admin_routes.dart';

/// Builds the admin router.
///
/// Every navigation is checked by [adminRedirect] against [session], and
/// re-checked whenever [refreshListenable] fires (the session changed).
/// Pages receive callbacks, so none of them depends on go_router.
GoRouter createAdminRouter({
  required AdminSessionCubit session,
  required Listenable refreshListenable,
  required BackendCapabilities capabilities,
  String initialLocation = AdminRoutes.dashboard,
}) {
  final unsavedChanges = UnsavedChangesGuard();

  Future<bool> confirmLeave(BuildContext context, GoRouterState _) =>
      unsavedChanges.confirmLeave(context);

  void closeForm(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AdminRoutes.products);

  // Section pages swap in place, like the pages of a website.
  Page<void> section(GoRouterState state, Widget child) =>
      NoTransitionPage<void>(key: state.pageKey, child: child);

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) => adminRedirect(session.state, state.uri),
    routes: [
      GoRoute(
        path: AdminRoutes.root,
        redirect: (_, _) => AdminRoutes.dashboard,
      ),
      GoRoute(
        path: AdminRoutes.signIn,
        pageBuilder: (context, state) =>
            section(state, SignInPage(capabilities: capabilities)),
      ),
      GoRoute(
        path: AdminRoutes.loading,
        pageBuilder: (context, state) =>
            section(state, const AdminLoadingPage()),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(
          location: state.uri.path,
          capabilities: capabilities,
          onNavigate: (destination) => context.go(destination.path),
          child: child,
        ),
        routes: [
          GoRoute(
            path: AdminRoutes.dashboard,
            pageBuilder: (context, state) => section(
              state,
              DashboardPage(
                onOpenProducts: () => context.go(AdminRoutes.products),
                onEditProduct: (id) => context.go(AdminRoutes.editProduct(id)),
              ),
            ),
          ),
          GoRoute(
            path: AdminRoutes.products,
            pageBuilder: (context, state) => section(
              state,
              AdminProductsPage(
                capabilities: capabilities,
                onAddProduct: () => context.go(AdminRoutes.newProduct),
                onEditProduct: (product) =>
                    context.go(AdminRoutes.editProduct(product.id)),
              ),
            ),
            routes: [
              GoRoute(
                path: AdminRoutes.newProductSegment,
                onExit: confirmLeave,
                pageBuilder: (context, state) => section(
                  state,
                  ProductFormPage(
                    productId: null,
                    isEditing: false,
                    unsavedChangesGuard: unsavedChanges,
                    onClose: () => closeForm(context),
                  ),
                ),
              ),
              GoRoute(
                path: AdminRoutes.editProductSegment,
                onExit: confirmLeave,
                pageBuilder: (context, state) => section(
                  state,
                  ProductFormPage(
                    // Same strict id rules as the shopper app's links.
                    productId: AppRoutes.parseProductId(
                      state.pathParameters[AdminRoutes.productIdParam],
                    ),
                    isEditing: true,
                    unsavedChangesGuard: unsavedChanges,
                    onClose: () => closeForm(context),
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: AdminRoutes.orders,
            pageBuilder: (context, state) => section(
              state,
              AdminOrdersPage(
                onOrderSelected: (order) =>
                    context.go(AdminRoutes.order(order.id), extra: order),
              ),
            ),
            routes: [
              GoRoute(
                path: AdminRoutes.orderDetailsSegment,
                pageBuilder: (context, state) {
                  final extra = state.extra;
                  return section(
                    state,
                    AdminOrderDetailPage(
                      orderId:
                          state.pathParameters[AdminRoutes.orderIdParam] ?? '',
                      preview: extra is Order ? extra : null,
                      onBack: () => context.canPop()
                          ? context.pop()
                          : context.go(AdminRoutes.orders),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        RouteNotFoundPage(onBack: () => context.go(AdminRoutes.products)),
  );
}
