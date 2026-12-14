/// Why a set of credentials cannot be submitted.
enum CredentialsError { emailRequired, emailInvalid, passwordRequired }

/// An email and password typed into the sign-in form.
///
/// Not an `Equatable`: its `toString` would print the password into logs.
final class AdminCredentials {
  const AdminCredentials({required this.email, required this.password});

  final String email;

  /// Kept exactly as typed: spaces can be part of a password.
  final String password;

  /// A deliberately loose check (something@something.tld). The backend is
  /// the authority on which addresses exist.
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// The same credentials with surrounding whitespace removed from the
  /// email, which commonly sneaks in through autofill or pasting.
  AdminCredentials normalized() =>
      AdminCredentials(email: email.trim(), password: password);

  /// The problems that prevent submitting, empty when there are none.
  Set<CredentialsError> validate() {
    final trimmedEmail = email.trim();
    return {
      if (trimmedEmail.isEmpty)
        CredentialsError.emailRequired
      else if (!_emailPattern.hasMatch(trimmedEmail))
        CredentialsError.emailInvalid,
      if (password.isEmpty) CredentialsError.passwordRequired,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is AdminCredentials &&
      other.email == email &&
      other.password == password;

  @override
  int get hashCode => Object.hash(email, password);

  @override
  String toString() => 'AdminCredentials(email: $email, password: ***)';
}
