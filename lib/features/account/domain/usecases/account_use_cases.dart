import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/account_details.dart';
import '../entities/customer.dart';
import '../repositories/customer_auth_repository.dart';

// The account use cases are one-liners over the repository, except for the
// validation, so they share a file. Each validates before calling the
// backend, so no implementation ever receives details that break the rules.

class WatchCustomer {
  const WatchCustomer(this._repository);

  final CustomerAuthRepository _repository;

  Stream<Customer?> call() => _repository.watchCustomer();
}

class SignInCustomer {
  const SignInCustomer(this._repository);

  final CustomerAuthRepository _repository;

  Future<Result<Customer>> call(AccountDetails details) async {
    final normalized = details.normalized();
    if (normalized.validateForSignIn().isNotEmpty) {
      return const FailureResult(InvalidInputFailure('Invalid sign-in'));
    }
    return _repository.signInWithEmail(normalized);
  }
}

class RegisterCustomer {
  const RegisterCustomer(this._repository);

  final CustomerAuthRepository _repository;

  Future<Result<Customer>> call(AccountDetails details) async {
    final normalized = details.normalized();
    if (normalized.validateForRegistration().isNotEmpty) {
      return const FailureResult(InvalidInputFailure('Invalid registration'));
    }
    return _repository.register(normalized);
  }
}

class SignInWithGoogle {
  const SignInWithGoogle(this._repository);

  final CustomerAuthRepository _repository;

  /// Gives `null` when the shopper cancels.
  Future<Result<Customer?>> call() => _repository.signInWithGoogle();
}

class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final CustomerAuthRepository _repository;

  Future<Result<void>> call(String email) async {
    final trimmed = email.trim();
    if (AccountDetails(email: trimmed).validateEmail().isNotEmpty) {
      return const FailureResult(InvalidInputFailure('Invalid email'));
    }
    return _repository.sendPasswordReset(trimmed);
  }
}

class SignOutCustomer {
  const SignOutCustomer(this._repository);

  final CustomerAuthRepository _repository;

  Future<Result<void>> call() => _repository.signOut();
}
