import '../errors/failures.dart';
import 'l10n.dart';

/// Turns a domain [Failure] into text a person can act on.
///
/// This is the only place failures become words. Technical details
/// (`debugMessage`) are never shown. The exhaustive `switch` means a new
/// failure type cannot ship without a message.
extension FailureMessage on Failure {
  String message(AppLocalizations l10n) => switch (this) {
    DataLoadFailure() => l10n.errorDataLoad,
    DataFormatFailure() => l10n.errorDataFormat,
    ProductNotFoundFailure() => l10n.productNotFoundMessage,
    BackendUnavailableFailure() => l10n.errorBackendUnavailable,
    InvalidCredentialsFailure() => l10n.errorInvalidCredentials,
    PermissionDeniedFailure() => l10n.errorPermissionDenied,
    TooManyAttemptsFailure() => l10n.errorTooManyAttempts,
    EmailInUseFailure() => l10n.errorEmailInUse,
    InvalidInputFailure() => l10n.errorInvalidInput,
    PaymentDeclinedFailure(:final reason) => switch (reason) {
      PaymentDeclineReason.declined => l10n.paymentDeclined,
      PaymentDeclineReason.insufficientFunds => l10n.paymentInsufficientFunds,
      PaymentDeclineReason.expiredCard => l10n.paymentExpiredCard,
      PaymentDeclineReason.incorrectCvc => l10n.paymentIncorrectCvc,
      PaymentDeclineReason.processingError => l10n.paymentProcessingError,
    },
    OrderNotFoundFailure() => l10n.orderNotFound,
    ConflictFailure() => l10n.errorConflict,
    UnexpectedFailure() => l10n.errorUnexpected,
  };
}
