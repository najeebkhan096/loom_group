import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/account_details.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_auth_repository.dart';

/// Accounts with the bundled catalogue: there is no backend, so nobody is
/// signed in and every attempt says so, rather than pretending to work.
class UnconnectedCustomerAuthRepository implements CustomerAuthRepository {
  const UnconnectedCustomerAuthRepository();

  static const _failure = BackendUnavailableFailure(
    'No accounts with the bundled catalogue.',
  );

  @override
  Stream<Customer?> watchCustomer() => Stream.value(null);

  @override
  Future<Result<Customer>> signInWithEmail(AccountDetails details) async =>
      const FailureResult(_failure);

  @override
  Future<Result<Customer>> register(AccountDetails details) async =>
      const FailureResult(_failure);

  @override
  Future<Result<Customer?>> signInWithGoogle() async =>
      const FailureResult(_failure);

  @override
  Future<Result<void>> sendPasswordReset(String email) async =>
      const FailureResult(_failure);

  @override
  Future<Result<void>> signOut() async => const Success<void>(null);
}
