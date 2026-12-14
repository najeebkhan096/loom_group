import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/customer.dart';
import '../../../domain/usecases/account_use_cases.dart';

part 'account_session_state.dart';

/// The shopper's session, for the whole app.
///
/// It mirrors the repository's stream, so signing in or out anywhere
/// updates the header and the account screen together. Browsing never
/// needs an account.
class AccountSessionCubit extends Cubit<AccountSessionState> {
  AccountSessionCubit({
    required WatchCustomer watchCustomer,
    required SignOutCustomer signOutCustomer,
  }) : _signOutCustomer = signOutCustomer,
       super(const AccountRestoring()) {
    _subscription = watchCustomer().listen(
      (customer) => emit(
        customer == null ? const AccountSignedOut() : AccountSignedIn(customer),
      ),
      // A broken stream must not leave the app stuck on "restoring".
      onError: (Object _) => emit(const AccountSignedOut()),
    );
  }

  final SignOutCustomer _signOutCustomer;
  late final StreamSubscription<Customer?> _subscription;

  /// Ends the session. Returns the failure, if any, for the caller to show.
  /// On success the stream reports the change.
  Future<Failure?> signOut() async => switch (await _signOutCustomer()) {
    Success() => null,
    FailureResult(:final failure) => failure,
  };

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
