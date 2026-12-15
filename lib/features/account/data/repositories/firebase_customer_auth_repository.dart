import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/firebase_failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/account_details.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_auth_repository.dart';
import '../datasources/google_account_source.dart';

/// [CustomerAuthRepository] backed by Firebase Auth, with email and
/// password, or a Google account.
///
/// Shoppers and admins share the project's accounts. That is harmless: the
/// admin app also requires an admin record, which only the store owner can
/// create.
class FirebaseCustomerAuthRepository implements CustomerAuthRepository {
  FirebaseCustomerAuthRepository({
    required FirebaseAuth auth,
    required GoogleAccountSource google,
  }) : _auth = auth,
       _google = google;

  final FirebaseAuth _auth;
  final GoogleAccountSource _google;

  static const String _logName = 'FirebaseCustomerAuthRepository';

  /// `userChanges` rather than `authStateChanges`, so a name set right
  /// after creating an account reaches the screen too.
  @override
  Stream<Customer?> watchCustomer() => _auth.userChanges().map(
    (user) => user == null ? null : _toCustomer(user),
  );

  @override
  Future<Result<Customer>> signInWithEmail(AccountDetails details) =>
      _guard(() async {
        final credential = await _auth.signInWithEmailAndPassword(
          email: details.email,
          password: details.password,
        );
        return _toCustomer(_userOf(credential));
      });

  @override
  Future<Result<Customer>> register(AccountDetails details) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: details.email,
      password: details.password,
    );
    final user = _userOf(credential);
    try {
      await user.updateDisplayName(details.name);
    } on FirebaseException catch (error) {
      // The account exists either way; the name can be set later.
      developer.log('Could not save the name: ${error.code}', name: _logName);
    }
    return Customer(
      id: user.uid,
      email: user.email ?? details.email,
      name: details.name,
    );
  });

  @override
  Future<Result<Customer?>> signInWithGoogle() => _guard(() async {
    final idToken = await _google.pickIdToken();
    if (idToken == null) return null;
    final credential = await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    return _toCustomer(_userOf(credential));
  });

  @override
  Future<Result<void>> sendPasswordReset(String email) async {
    final result = await _guard(
      () => _auth.sendPasswordResetEmail(email: email),
    );
    // Never reveal whether an email has an account.
    return switch (result) {
      FailureResult(failure: InvalidCredentialsFailure()) =>
        const Success<void>(null),
      _ => result,
    };
  }

  @override
  Future<Result<void>> signOut() => _guard(() async {
    try {
      await _google.signOut();
    } on Exception catch (error) {
      // Signing out of Firebase is what matters; the picker just remembers
      // the last account.
      developer.log('Google sign-out failed: $error', name: _logName);
    }
    await _auth.signOut();
  });

  static User _userOf(UserCredential credential) =>
      credential.user ??
      (throw const DataLoadException('Sign-in returned no user'));

  static Customer _toCustomer(User user) => Customer(
    id: user.uid,
    email: user.email ?? '',
    name: (user.displayName ?? '').trim(),
  );

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on FirebaseException catch (error) {
      return FailureResult(failureFromFirebase(error));
    } on DataSourceException catch (error) {
      return FailureResult(UnexpectedFailure(error.toString()));
    } on Exception catch (error) {
      return FailureResult(UnexpectedFailure(error.toString()));
    }
  }
}
