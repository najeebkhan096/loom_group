/// A broken rule in the account form.
enum AccountDetailsError {
  nameRequired,
  nameTooLong,
  emailRequired,
  emailInvalid,
  passwordRequired,
  passwordTooShort,
}

/// What a shopper typed to sign in or create an account.
///
/// Not an `Equatable` with a generated `toString`: the password must never
/// end up in logs.
final class AccountDetails {
  const AccountDetails({this.name = '', this.email = '', this.password = ''});

  static const int minPasswordLength = 8;
  static const int maxNameLength = 60;

  /// Only used when creating an account.
  final String name;
  final String email;

  /// Kept exactly as typed: spaces can be part of a password.
  final String password;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// The details as they will be sent: name and email trimmed.
  AccountDetails normalized() => AccountDetails(
    name: name.trim().replaceAll(RegExp(r'\s+'), ' '),
    email: email.trim(),
    password: password,
  );

  Set<AccountDetailsError> validateEmail() {
    final value = email.trim();
    return {
      if (value.isEmpty)
        AccountDetailsError.emailRequired
      else if (!_emailPattern.hasMatch(value))
        AccountDetailsError.emailInvalid,
    };
  }

  /// Problems that prevent signing in: the backend checks the password.
  Set<AccountDetailsError> validateForSignIn() => {
    ...validateEmail(),
    if (password.isEmpty) AccountDetailsError.passwordRequired,
  };

  /// Problems that prevent creating an account.
  Set<AccountDetailsError> validateForRegistration() {
    final trimmedName = normalized().name;
    return {
      if (trimmedName.isEmpty)
        AccountDetailsError.nameRequired
      else if (trimmedName.length > maxNameLength)
        AccountDetailsError.nameTooLong,
      ...validateEmail(),
      if (password.isEmpty)
        AccountDetailsError.passwordRequired
      else if (password.length < minPasswordLength)
        AccountDetailsError.passwordTooShort,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is AccountDetails &&
      other.name == name &&
      other.email == email &&
      other.password == password;

  @override
  int get hashCode => Object.hash(name, email, password);

  @override
  String toString() =>
      'AccountDetails(name: $name, email: $email, password: ***)';
}
