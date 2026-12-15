import 'package:flutter/widgets.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../products/presentation/widgets/price_text.dart';
import '../../domain/entities/catalogue_summary.dart';
import '../../domain/entities/draft_image.dart';
import '../../domain/entities/product_draft.dart';

/// The photo size limit, for people: "5 MB".
const String maxPhotoSize = '${PickedImage.maxBytes ~/ (1024 * 1024)} MB';

/// Validation messages for product drafts. The rules and their limits come
/// from [ProductDraft], so the text can't drift from what is enforced.
extension ProductDraftErrorMessage on ProductDraftError {
  String message(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      ProductDraftError.titleRequired => l10n.titleRequired,
      ProductDraftError.titleTooLong => l10n.titleTooLong(
        ProductDraft.maxTitleLength,
      ),
      ProductDraftError.categoryRequired => l10n.categoryRequired,
      ProductDraftError.categoryTooLong => l10n.categoryTooLong(
        ProductDraft.maxCategoryLength,
      ),
      ProductDraftError.priceInvalid => l10n.priceInvalid,
      ProductDraftError.priceTooHigh => l10n.priceTooHigh(
        PriceText.format(context, ProductDraft.maxPrice),
      ),
      ProductDraftError.descriptionTooLong => l10n.descriptionTooLong(
        ProductDraft.maxDescriptionLength,
      ),
      ProductDraftError.tooManyImages => l10n.tooManyImages(
        ProductDraft.maxImages,
      ),
      ProductDraftError.imageTooLarge => l10n.imageTooLarge(maxPhotoSize),
      ProductDraftError.imageTypeUnsupported => l10n.imageTypeUnsupported,
    };
  }
}

extension ProductIssueLabel on ProductIssue {
  String label(AppLocalizations l10n) => switch (this) {
    ProductIssue.noDescription => l10n.issueNoDescription,
    ProductIssue.noImage => l10n.issueNoImage,
    ProductIssue.noReviews => l10n.issueNoReviews,
  };
}

extension PickedImageProblemLabel on PickedImageProblem {
  String label(AppLocalizations l10n) => switch (this) {
    PickedImageProblem.tooLarge => l10n.photoProblemTooLarge,
    PickedImageProblem.unsupportedType => l10n.photoProblemType,
  };
}
