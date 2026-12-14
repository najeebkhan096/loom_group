part of 'account_session_cubit.dart';

sealed class AccountSessionState extends Equatable {
  const AccountSessionState();

  @override
  List<Object?> get props => const [];
}

/// Waiting for the backend to report a stored session.
final class AccountRestoring extends AccountSessionState {
  const AccountRestoring();
}

final class AccountSignedOut extends AccountSessionState {
  const AccountSignedOut();
}

final class AccountSignedIn extends AccountSessionState {
  const AccountSignedIn(this.customer);

  final Customer customer;

  @override
  List<Object?> get props => [customer];
}
