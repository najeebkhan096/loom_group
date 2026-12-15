import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/firebase_failures.dart';
import '../../../../core/firebase/loom_firebase.dart';
import '../../../../core/utils/json_reader.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/admin_credentials.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/repositories/admin_auth_repository.dart';

/// [AdminAuthRepository] backed by Firebase Auth (email and password).
///
/// Having an account is not enough to use the admin: the account must also
/// have a document in the `admins` collection, keyed by its uid. Only the
/// store owner can create those, in the Firebase console; the security
/// rules forbid clients from writing them, and they gate every catalogue
/// write on the same document, so this check is a convenience for the UI
/// and not the security boundary.
///
/// Signed-in accounts without admin access are signed straight out again.
class FirebaseAdminAuthRepository implements AdminAuthRepository {
  FirebaseAdminAuthRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const String _logName = 'FirebaseAdminAuthRepository';

  @override
  Stream<AdminUser?> watchCurrentUser() =>
      _auth.authStateChanges().asyncMap((user) async {
        if (user == null) return null;
        try {
          final admin = await _adminFor(user);
          if (admin == null) await _auth.signOut();
          return admin;
        } on FirebaseException catch (error) {
          // Without the admin check the session can't be trusted; treat it
          // as signed out, and let the person sign in again.
          developer.log('Admin check failed: ${error.code}', name: _logName);
          return null;
        }
      });

  @override
  Future<Result<AdminUser>> signIn(AdminCredentials credentials) async {
    final normalized = credentials.normalized();
    try {
      final signedIn = await _auth.signInWithEmailAndPassword(
        email: normalized.email,
        password: normalized.password,
      );
      final user = signedIn.user;
      if (user == null) {
        return const FailureResult(
          UnexpectedFailure('Sign-in returned no user.'),
        );
      }
      final AdminUser? admin;
      try {
        admin = await _adminFor(user);
      } on FirebaseException {
        // Don't leave a session behind that the admin can't see or end.
        await _auth.signOut();
        rethrow;
      }
      if (admin == null) {
        await _auth.signOut();
        return const FailureResult(
          PermissionDeniedFailure('The account is not an admin.'),
        );
      }
      return Success(admin);
    } on FirebaseException catch (error) {
      return FailureResult(failureFromFirebase(error));
    } on Exception catch (error) {
      return FailureResult(UnexpectedFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _auth.signOut();
      return const Success<void>(null);
    } on FirebaseException catch (error) {
      return FailureResult(failureFromFirebase(error));
    } on Exception catch (error) {
      return FailureResult(UnexpectedFailure(error.toString()));
    }
  }

  /// The admin profile of [user], or `null` when the account has no admin
  /// access. A name in the admin document wins over the account's own.
  Future<AdminUser?> _adminFor(User user) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.admins)
        .doc(user.uid)
        .get();
    final data = snapshot.data();
    if (data == null) return null;
    final name = JsonReader.readString(data['name']);
    return AdminUser(
      id: user.uid,
      email: user.email ?? '',
      name: name.isNotEmpty ? name : (user.displayName ?? '').trim(),
    );
  }
}
