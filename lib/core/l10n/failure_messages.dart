import '../errors/failures.dart';
import 'l10n.dart';

/// Turns a domain [Failure] into text a shopper can act on.
///
/// This is the only place failures become words. Technical details
/// (`debugMessage`) are never shown. The exhaustive `switch` means a new
/// failure type cannot ship without a message.
extension FailureMessage on Failure {
  String message(AppLocalizations l10n) => switch (this) {
    DataLoadFailure() => l10n.errorDataLoad,
    DataFormatFailure() => l10n.errorDataFormat,
    ProductNotFoundFailure() => l10n.productNotFoundMessage,
    UnexpectedFailure() => l10n.errorUnexpected,
  };
}
