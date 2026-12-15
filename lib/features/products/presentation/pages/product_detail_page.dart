import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/entities/product.dart';
import '../bloc/product_detail/product_detail_cubit.dart';
import '../widgets/product_detail_app_bar.dart';
import '../widgets/product_detail_info.dart';

/// Route entry for the product details screen.
///
/// [productId] is `null` when the route parameter is not a valid id, which
/// is shown as "not found" without loading anything. [preview] is the
/// product already known to the listing, if any (see [ProductDetailCubit]).
/// Navigation is passed in through [onBack], so the screen doesn't know about
/// the router.
///
/// [bottomBarBuilder] adds a bar under a loaded product, for example "Add to
/// cart". The app shell supplies it, so this feature doesn't depend on the
/// cart.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    required this.productId,
    required this.onBack,
    this.preview,
    this.bottomBarBuilder,
    super.key,
  });

  final int? productId;
  final VoidCallback onBack;
  final Product? preview;
  final ProductBarBuilder? bottomBarBuilder;

  @override
  Widget build(BuildContext context) {
    final id = productId;
    if (id == null) return ProductNotFoundView(onBack: onBack);

    return BlocProvider(
      create: (_) => sl<ProductDetailCubit>()..load(id, preview: preview),
      child: ProductDetailView(
        onBack: onBack,
        bottomBarBuilder: bottomBarBuilder,
      ),
    );
  }
}

/// Builds a bar shown under [product].
typedef ProductBarBuilder = Widget Function(Product product);

/// The product details UI. Reads [ProductDetailCubit] from the context.
class ProductDetailView extends StatelessWidget {
  const ProductDetailView({
    required this.onBack,
    this.bottomBarBuilder,
    super.key,
  });

  final VoidCallback onBack;
  final ProductBarBuilder? bottomBarBuilder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) => switch (state) {
        ProductDetailLoading() => _DetailScaffold(onBack: onBack),
        ProductDetailLoaded(:final product) => _DetailScaffold(
          onBack: onBack,
          product: product,
          bottomBar: bottomBarBuilder?.call(product),
        ),
        ProductDetailNotFound() => ProductNotFoundView(onBack: onBack),
        ProductDetailFailure(:final failure) => _MessageScaffold(
          onBack: onBack,
          child: StateView(
            icon: Icons.cloud_off_rounded,
            title: context.l10n.loadErrorTitle,
            message: failure.message(context.l10n),
            actionLabel: context.l10n.tryAgain,
            onAction: context.read<ProductDetailCubit>().retry,
            tone: StateViewTone.error,
          ),
        ),
      },
    );
  }
}

/// Shown for unknown or malformed product ids.
class ProductNotFoundView extends StatelessWidget {
  const ProductNotFoundView({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _MessageScaffold(
      onBack: onBack,
      child: StateView(
        icon: Icons.inventory_2_outlined,
        title: l10n.productNotFoundTitle,
        message: l10n.productNotFoundMessage,
        actionLabel: l10n.backToProducts,
        onAction: onBack,
      ),
    );
  }
}

/// The image-and-content layout, with a skeleton while [product] is null.
class _DetailScaffold extends StatelessWidget {
  const _DetailScaffold({required this.onBack, this.product, this.bottomBar});

  final VoidCallback onBack;
  final Product? product;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final product = this.product;
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: bottomBar,
      body: Stack(
        children: [
          Semantics(
            sortKey: const OrdinalSortKey(1),
            child: _content(context, product, gutter),
          ),
          // Painted above the content, but read first by screen readers.
          PositionedDirectional(
            top: ProductDetailAppBar.backButtonTop(context),
            start: gutter,
            child: Semantics(
              sortKey: const OrdinalSortKey(0),
              child: CircleIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: context.l10n.back,
                onPressed: onBack,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, Product? product, double gutter) {
    return CustomScrollView(
      slivers: [
        ProductDetailAppBar(product: product),
        SliverToBoxAdapter(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  0,
                  gutter,
                  AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
                ),
                child: product == null
                    ? const ProductDetailInfoSkeleton()
                    : ProductDetailInfo(product: product),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A full-screen message with the floating back button.
class _MessageScaffold extends StatelessWidget {
  const _MessageScaffold({required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
                child: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: context.l10n.back,
                  onPressed: onBack,
                ),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
