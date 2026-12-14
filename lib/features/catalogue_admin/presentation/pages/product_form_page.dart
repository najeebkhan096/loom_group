import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/routing/unsaved_changes_guard.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/inline_message.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../products/presentation/widgets/product_image.dart';
import '../../../products/presentation/widgets/rating_view.dart';
import '../../domain/entities/product_draft.dart';
import '../bloc/product_form/product_form_cubit.dart';
import '../widgets/admin_layout.dart';
import '../widgets/product_draft_messages.dart';

/// Route entry for creating a product, or editing one.
///
/// [isEditing] with a `null` [productId] means the link named an invalid
/// id, which is shown as "not found" without loading anything.
class ProductFormPage extends StatelessWidget {
  const ProductFormPage({
    required this.productId,
    required this.isEditing,
    required this.onClose,
    this.unsavedChangesGuard,
    super.key,
  });

  final int? productId;
  final bool isEditing;

  /// Leaves the form, back to the product list.
  final VoidCallback onClose;

  final UnsavedChangesGuard? unsavedChangesGuard;

  @override
  Widget build(BuildContext context) {
    if (isEditing && productId == null) {
      return _ProductNotFound(onClose: onClose);
    }
    return BlocProvider(
      create: (_) => sl<ProductFormCubit>()..load(productId: productId),
      child: ProductFormView(
        onClose: onClose,
        unsavedChangesGuard: unsavedChangesGuard,
      ),
    );
  }
}

/// The product form UI. Reads [ProductFormCubit] from the context.
class ProductFormView extends StatefulWidget {
  const ProductFormView({
    required this.onClose,
    this.unsavedChangesGuard,
    super.key,
  });

  final VoidCallback onClose;
  final UnsavedChangesGuard? unsavedChangesGuard;

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final _title = TextEditingController();
  final _category = TextEditingController();
  final _price = TextEditingController();
  final _description = TextEditingController();
  final _image = TextEditingController();

  late final ProductFormCubit _cubit = context.read<ProductFormCubit>();

  @override
  void initState() {
    super.initState();
    widget.unsavedChangesGuard?.attach(_hasUnsavedChanges);
    if (_cubit.state.status == ProductFormStatus.editing) {
      _fill(_cubit.state.draft);
    }
  }

  @override
  void dispose() {
    widget.unsavedChangesGuard?.detach(_hasUnsavedChanges);
    for (final controller in [
      _title,
      _category,
      _price,
      _description,
      _image,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _hasUnsavedChanges() {
    final state = _cubit.state;
    return state.isDirty && state.status != ProductFormStatus.saved;
  }

  void _fill(ProductDraft draft) {
    _title.text = draft.title;
    _category.text = draft.category;
    _price.text = switch (draft.price) {
      null => '',
      final price when price == price.roundToDouble() => price.toStringAsFixed(
        0,
      ),
      final price => price.toStringAsFixed(2),
    };
    _description.text = draft.description;
    _image.text = draft.image;
  }

  void _pickCategory(String category) {
    _category.text = category;
    _cubit.categoryChanged(category);
  }

  void _onStateChanged(BuildContext context, ProductFormState state) {
    switch (state.status) {
      case ProductFormStatus.editing:
        _fill(state.draft);
      case ProductFormStatus.saved:
        final title = state.savedProduct?.title ?? state.draft.title;
        final l10n = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.isEditing
                  ? l10n.productUpdated(title)
                  : l10n.productCreated(title),
            ),
          ),
        );
        widget.onClose();
      case ProductFormStatus.loading ||
          ProductFormStatus.notFound ||
          ProductFormStatus.loadFailure ||
          ProductFormStatus.saving:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ProductFormCubit, ProductFormState>(
      // Fill the fields once, when the loaded values arrive, and react to
      // the save once it completes. Typing never rewrites the fields.
      listenWhen: (previous, current) =>
          (previous.status == ProductFormStatus.loading &&
              current.status == ProductFormStatus.editing) ||
          (previous.status != ProductFormStatus.saved &&
              current.status == ProductFormStatus.saved),
      listener: _onStateChanged,
      builder: (context, state) => switch (state.status) {
        ProductFormStatus.loading => Center(
          child: CircularProgressIndicator(semanticsLabel: l10n.loadingProduct),
        ),
        ProductFormStatus.notFound => _ProductNotFound(onClose: widget.onClose),
        ProductFormStatus.loadFailure => StateView(
          icon: Icons.cloud_off_rounded,
          title: l10n.loadErrorTitle,
          message: state.failure?.message(l10n),
          actionLabel: l10n.tryAgain,
          onAction: _cubit.retry,
          tone: StateViewTone.error,
        ),
        ProductFormStatus.editing ||
        ProductFormStatus.saving ||
        ProductFormStatus.saved => _form(context, state),
      },
    );
  }

  Widget _form(BuildContext context, ProductFormState state) {
    final l10n = context.l10n;
    final errors = state.visibleErrors;
    final locked = state.status != ProductFormStatus.editing;

    String? errorFor(ProductField field) => errors[field]?.message(context);

    final details = AdminCard(
      title: l10n.detailsSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            enabled: !locked,
            maxLength: ProductDraft.maxTitleLength,
            textInputAction: TextInputAction.next,
            onChanged: _cubit.titleChanged,
            decoration: InputDecoration(
              labelText: l10n.fieldTitle,
              errorText: errorFor(ProductField.title),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _category,
            enabled: !locked,
            maxLength: ProductDraft.maxCategoryLength,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            onChanged: _cubit.categoryChanged,
            decoration: InputDecoration(
              labelText: l10n.fieldCategory,
              hintText: l10n.fieldCategoryHint,
              errorText: errorFor(ProductField.category),
            ),
          ),
          if (state.categories.isNotEmpty) ...[
            Text(l10n.existingCategories, style: _labelStyle(context)),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final category in state.categories)
                  _CategoryChip(
                    category: category,
                    selected: state.draft.category.trim() == category,
                    onSelected: locked ? null : () => _pickCategory(category),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          TextField(
            controller: _price,
            enabled: !locked,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
            ],
            textInputAction: TextInputAction.next,
            onChanged: _cubit.priceChanged,
            decoration: InputDecoration(
              labelText: l10n.fieldPrice,
              hintText: l10n.fieldPriceHint,
              prefixText: r'$ ',
              errorText: errorFor(ProductField.price),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _description,
            enabled: !locked,
            minLines: 4,
            maxLines: 10,
            maxLength: ProductDraft.maxDescriptionLength,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: _cubit.descriptionChanged,
            decoration: InputDecoration(
              labelText: l10n.fieldDescription,
              alignLabelWithHint: true,
              helperText: l10n.optionalField,
              errorText: errorFor(ProductField.description),
            ),
          ),
        ],
      ),
    );

    final imageError = state.errors[ProductField.image];
    final previewUrl = imageError == null ? state.draft.image.trim() : '';
    final image = AdminCard(
      title: l10n.imageSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _image,
            enabled: !locked,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onChanged: _cubit.imageChanged,
            decoration: InputDecoration(
              labelText: l10n.fieldImageUrl,
              hintText: l10n.fieldImageUrlHint,
              helperText: l10n.optionalField,
              errorText: errorFor(ProductField.image),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: ProductImage(
                imageUrl: previewUrl,
                semanticLabel: state.draft.title.trim().isEmpty
                    ? null
                    : state.draft.title.trim(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                placeholderIconSize: 40,
              ),
            ),
          ),
          if (previewUrl.isEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.imagePreviewEmpty, style: _labelStyle(context)),
          ],
        ],
      ),
    );

    final product = state.product;
    final reviews = product == null
        ? null
        : AdminCard(
            title: l10n.reviewsSection,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RatingView.full(
                  rating: product.rating,
                  reviewCount: product.reviewCount,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.reviewsManagedNotice, style: _labelStyle(context)),
              ],
            ),
          );

    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        image,
        if (reviews != null) ...[
          const SizedBox(height: AppSpacing.xl),
          reviews,
        ],
      ],
    );

    return AdminPageBody(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: widget.onClose,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(l10n.backToProductList),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AdminPageHeader(
          title: state.isEditing ? l10n.editProductTitle : l10n.newProductTitle,
          subtitle: product?.title,
          actions: [
            OutlinedButton(
              onPressed: locked ? null : widget.onClose,
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: locked ? null : _cubit.submit,
              child: state.isSaving
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onInk,
                        semanticsLabel: l10n.loadingProduct,
                      ),
                    )
                  : Text(state.isEditing ? l10n.saveChanges : l10n.saveProduct),
            ),
          ],
        ),
        if (state.failure case final failure?) ...[
          InlineMessage(
            message: failure.message(l10n),
            tone: InlineMessageTone.error,
          ),
          const SizedBox(height: AppSpacing.lg),
        ] else if (errors.isNotEmpty) ...[
          InlineMessage(
            message: l10n.formHasErrors,
            tone: InlineMessageTone.error,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < AdminLayout.twoColumnBreakpoint) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  details,
                  const SizedBox(height: AppSpacing.xl),
                  side,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: details),
                const SizedBox(width: AppSpacing.xl),
                Expanded(flex: 2, child: side),
              ],
            );
          },
        ),
      ],
    );
  }

  TextStyle? _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall;
}

/// A suggested category, styled like the shopper app's category chips.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onSelected,
  });

  final String category;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    return ChoiceChip(
      label: Text(category),
      selected: selected,
      onSelected: onSelected == null ? null : (_) => onSelected(),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: selected ? AppColors.onInk : AppColors.ink,
      ),
      side: BorderSide(color: selected ? AppColors.ink : AppColors.border),
    );
  }
}

class _ProductNotFound extends StatelessWidget {
  const _ProductNotFound({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StateView(
      icon: Icons.inventory_2_outlined,
      title: l10n.productNotFoundTitle,
      message: l10n.productNotFoundMessage,
      actionLabel: l10n.backToProducts,
      onAction: onClose,
    );
  }
}
