import 'package:equatable/equatable.dart';

/// A shopper signed in to the store app.
class Customer extends Equatable {
  const Customer({required this.id, required this.email, this.name = ''});

  final String id;

  /// Empty for the rare account without one.
  final String email;

  /// Display name. Empty when the account has none.
  final String name;

  /// How the account is shown: its name, or else its email.
  String get displayLabel => name.isNotEmpty ? name : email;

  /// The letter shown in the account avatar. Reads a whole code point, so
  /// a name starting with an emoji or a non-Latin letter isn't cut in half.
  String get initial {
    final label = displayLabel.trim();
    return label.isEmpty
        ? '?'
        : String.fromCharCode(label.runes.first).toUpperCase();
  }

  @override
  List<Object?> get props => [id, email, name];
}
