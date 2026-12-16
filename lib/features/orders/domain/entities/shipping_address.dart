import 'package:equatable/equatable.dart';

enum AddressField { fullName, phone, line1, line2, city, postalCode, country }

enum AddressError {
  required,
  tooLong,

  /// Not a phone number: digits, spaces and `+-()` only, 7 to 15 digits.
  invalidPhone,
}

/// Where an order is delivered.
class ShippingAddress extends Equatable {
  const ShippingAddress({
    this.fullName = '',
    this.phone = '',
    this.line1 = '',
    this.line2 = '',
    this.city = '',
    this.postalCode = '',
    this.country = '',
  });

  static const int maxLength = 80;

  final String fullName;
  final String phone;
  final String line1;

  /// Optional: apartment, suite, floor.
  final String line2;
  final String city;

  /// Optional: not every country uses postal codes.
  final String postalCode;
  final String country;

  static final RegExp _phoneCharacters = RegExp(r'^[0-9 +\-()]+$');

  ShippingAddress normalized() => ShippingAddress(
    fullName: _clean(fullName),
    phone: _clean(phone),
    line1: _clean(line1),
    line2: _clean(line2),
    city: _clean(city),
    postalCode: _clean(postalCode).toUpperCase(),
    country: _clean(country),
  );

  static String _clean(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// The first problem of each field, on the normalized address.
  Map<AddressField, AddressError> validate() {
    final address = normalized();
    final errors = <AddressField, AddressError>{};
    void check(AddressField field, String value, {bool optional = false}) {
      if (value.isEmpty && !optional) {
        errors[field] = AddressError.required;
      } else if (value.length > maxLength) {
        errors[field] = AddressError.tooLong;
      }
    }

    check(AddressField.fullName, address.fullName);
    check(AddressField.phone, address.phone);
    check(AddressField.line1, address.line1);
    check(AddressField.line2, address.line2, optional: true);
    check(AddressField.city, address.city);
    check(AddressField.postalCode, address.postalCode, optional: true);
    check(AddressField.country, address.country);

    if (!errors.containsKey(AddressField.phone)) {
      final digits = address.phone.replaceAll(RegExp('[^0-9]'), '').length;
      if (!_phoneCharacters.hasMatch(address.phone) ||
          digits < 7 ||
          digits > 15) {
        errors[AddressField.phone] = AddressError.invalidPhone;
      }
    }
    return errors;
  }

  bool get isValid => validate().isEmpty;

  /// The address as printed on a label, one line per part.
  List<String> get lines => [
    fullName,
    line1,
    if (line2.isNotEmpty) line2,
    [if (postalCode.isNotEmpty) postalCode, city].join(' '),
    country,
    phone,
  ];

  ShippingAddress copyWith({
    String? fullName,
    String? phone,
    String? line1,
    String? line2,
    String? city,
    String? postalCode,
    String? country,
  }) => ShippingAddress(
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    line1: line1 ?? this.line1,
    line2: line2 ?? this.line2,
    city: city ?? this.city,
    postalCode: postalCode ?? this.postalCode,
    country: country ?? this.country,
  );

  @override
  List<Object?> get props => [
    fullName,
    phone,
    line1,
    line2,
    city,
    postalCode,
    country,
  ];
}
