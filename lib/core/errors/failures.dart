import 'package:equatable/equatable.dart';

/// A failure that the domain layer reports to its callers.
///
/// Failures describe *what* went wrong in business terms, independent of the
/// data source that produced them (JSON asset today; REST or Firestore later).
/// They intentionally carry no user-facing text: the presentation layer maps
/// each type to a localized message, so raw technical details never reach the
/// user. [debugMessage] exists for logging and tests only.
///
/// The hierarchy is `sealed`, so every `switch` over a [Failure] is checked for
/// exhaustiveness by the compiler. Adding a failure type in Phase 2 (for
/// example a network failure) will flag every place that must handle it.
sealed class Failure extends Equatable {
  const Failure([this.debugMessage]);

  /// Technical detail for logs and tests. Never shown to the user.
  final String? debugMessage;

  @override
  List<Object?> get props => [debugMessage];
}

/// The data source could not be read (missing asset, I/O error, or in the
/// future an unreachable server).
final class DataLoadFailure extends Failure {
  const DataLoadFailure([super.debugMessage]);
}

/// The data source was read but its content is malformed or cannot be parsed.
final class DataFormatFailure extends Failure {
  const DataFormatFailure([super.debugMessage]);
}

/// The requested product does not exist.
final class ProductNotFoundFailure extends Failure {
  const ProductNotFoundFailure(this.productId, [super.debugMessage]);

  final int productId;

  @override
  List<Object?> get props => [productId, debugMessage];
}

/// The operation needs a backend that is not connected.
///
/// Phase 1 has no backend, so admin writes and sign-in report this until a
/// Phase 2 repository is registered.
final class BackendUnavailableFailure extends Failure {
  const BackendUnavailableFailure([super.debugMessage]);
}

/// Sign-in was rejected: unknown account or wrong password. Deliberately one
/// type, so the UI cannot reveal which accounts exist.
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure([super.debugMessage]);
}

/// The signed-in account may not do this, for example a valid account that
/// is not an admin, or a write that the backend's security rules refused.
final class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure([super.debugMessage]);
}

/// An account with this email already exists, so it can't be created
/// again, or it was created with a different sign-in method.
final class EmailInUseFailure extends Failure {
  const EmailInUseFailure([super.debugMessage]);
}

/// The backend is throttling requests, typically after repeated failed
/// sign-ins.
final class TooManyAttemptsFailure extends Failure {
  const TooManyAttemptsFailure([super.debugMessage]);
}

/// Input broke a business rule. Screens validate before submitting, so this
/// only appears if a caller skipped that step.
final class InvalidInputFailure extends Failure {
  const InvalidInputFailure([super.debugMessage]);
}

/// Why a card payment was refused.
enum PaymentDeclineReason {
  /// The bank refused without saying why.
  declined,
  insufficientFunds,
  expiredCard,
  incorrectCvc,

  /// The payment provider failed; trying again may work.
  processingError,
}

/// The card was not charged.
final class PaymentDeclinedFailure extends Failure {
  const PaymentDeclinedFailure(this.reason, [super.debugMessage]);

  final PaymentDeclineReason reason;

  @override
  List<Object?> get props => [reason, debugMessage];
}

/// The requested order does not exist, or belongs to someone else.
final class OrderNotFoundFailure extends Failure {
  const OrderNotFoundFailure([super.debugMessage]);
}

/// The data changed since it was read, for example an order another admin
/// updated meanwhile. Reloading shows the current state.
final class ConflictFailure extends Failure {
  const ConflictFailure([super.debugMessage]);
}

/// Any error that was not anticipated by the layers below.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.debugMessage]);
}
