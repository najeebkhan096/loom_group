import 'package:equatable/equatable.dart';

/// A person signed in to the admin.
class AdminUser extends Equatable {
  const AdminUser({required this.id, required this.email, this.name = ''});

  final String id;
  final String email;

  /// Display name. Empty when the account has none.
  final String name;

  /// How the account is shown in the admin: its name, or else its email.
  String get displayLabel => name.isNotEmpty ? name : email;

  @override
  List<Object?> get props => [id, email, name];
}
