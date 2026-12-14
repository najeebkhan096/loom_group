import '../../../../core/utils/result.dart';
import '../entities/account_details.dart';
import '../entities/customer.dart';

/// Shopper accounts: email and password, or Google.
///
/// * `FirebaseCustomerAuthRepository`: Firebase Auth.
/// * `UnconnectedCustomerAuthRepository`: the bundled catalogue has no
///   accounts, and says so.
///
/// Implementations never throw: problems are returned as a `FailureResult`.
abstract interface class CustomerAuthRepository {
  /// Emits the signed-in customer, or `null`, straight away and then on
  /// every change.
  Stream<Customer?> watchCustomer();

  /// Rejected credentials give an `InvalidCredentialsFailure`.
  Future<Result<Customer>> signInWithEmail(AccountDetails details);

  /// An email already registered gives an `EmailInUseFailure`.
  Future<Result<Customer>> register(AccountDetails details);

  /// Gives `null` when the shopper closes the Google account picker.
  Future<Result<Customer?>> signInWithGoogle();

  /// Sends a password reset link. Succeeds whether or not the email has an
  /// account, so the form can't be used to find out who shops here.
  Future<Result<void>> sendPasswordReset(String email);

  Future<Result<void>> signOut();
}
