import 'package:equatable/equatable.dart';

enum CardBrand {
  visa,
  mastercard,
  amex,
  discover,
  unknown;

  /// The brand of a card number, from its leading digits.
  static CardBrand of(String digits) {
    if (digits.startsWith('4')) return CardBrand.visa;
    if (RegExp(r'^(5[1-5]|2[2-7])').hasMatch(digits)) {
      return CardBrand.mastercard;
    }
    if (RegExp('^3[47]').hasMatch(digits)) return CardBrand.amex;
    if (RegExp(r'^(6011|65|64[4-9])').hasMatch(digits)) {
      return CardBrand.discover;
    }
    return CardBrand.unknown;
  }

  /// American Express cards have 15 digits and a 4-digit security code.
  int get numberLength => this == CardBrand.amex ? 15 : 16;

  int get cvcLength => this == CardBrand.amex ? 4 : 3;
}

enum CardField { number, expiry, cvc, holderName }

enum CardError { required, invalidNumber, invalidExpiry, expired, invalidCvc }

/// Card details as typed at checkout.
///
/// They are validated here and handed straight to the payment gateway. The
/// app never stores them: an order keeps only the brand and last four
/// digits.
class PaymentCard extends Equatable {
  const PaymentCard({
    this.number = '',
    this.expiry = '',
    this.cvc = '',
    this.holderName = '',
  });

  /// As typed, possibly with spaces: "4242 4242 4242 4242".
  final String number;

  /// "MM/YY".
  final String expiry;
  final String cvc;
  final String holderName;

  String get digits => number.replaceAll(RegExp(r'\D'), '');

  CardBrand get brand => CardBrand.of(digits);

  String get last4 =>
      digits.length >= 4 ? digits.substring(digits.length - 4) : digits;

  /// Month and four-digit year, or `null` when [expiry] isn't MM/YY.
  (int, int)? get expiryDate {
    final match = RegExp(r'^\s*(\d{2})\s*/\s*(\d{2})\s*$').firstMatch(expiry);
    if (match == null) return null;
    final month = int.parse(match.group(1)!);
    if (month < 1 || month > 12) return null;
    return (month, 2000 + int.parse(match.group(2)!));
  }

  /// The first problem of each field. [now] decides whether the card has
  /// expired; a card is valid through the last day of its expiry month.
  Map<CardField, CardError> validate(DateTime now) {
    final errors = <CardField, CardError>{};
    final digits = this.digits;
    if (digits.isEmpty) {
      errors[CardField.number] = CardError.required;
    } else if (digits.length != brand.numberLength || !passesLuhn(digits)) {
      errors[CardField.number] = CardError.invalidNumber;
    }

    final date = expiryDate;
    if (expiry.trim().isEmpty) {
      errors[CardField.expiry] = CardError.required;
    } else if (date == null) {
      errors[CardField.expiry] = CardError.invalidExpiry;
    } else {
      final (month, year) = date;
      final firstInvalidDay = DateTime(year, month + 1);
      if (!now.isBefore(firstInvalidDay)) {
        errors[CardField.expiry] = CardError.expired;
      } else if (year > now.year + 20) {
        errors[CardField.expiry] = CardError.invalidExpiry;
      }
    }

    final cvc = this.cvc.trim();
    if (cvc.isEmpty) {
      errors[CardField.cvc] = CardError.required;
    } else if (!RegExp(r'^\d+$').hasMatch(cvc) ||
        cvc.length != brand.cvcLength) {
      errors[CardField.cvc] = CardError.invalidCvc;
    }

    if (holderName.trim().isEmpty) {
      errors[CardField.holderName] = CardError.required;
    }
    return errors;
  }

  /// The Luhn checksum every card number carries, which catches most typos.
  static bool passesLuhn(String digits) {
    var sum = 0;
    var doubleIt = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var digit = digits.codeUnitAt(i) - 48;
      if (digit < 0 || digit > 9) return false;
      if (doubleIt) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      doubleIt = !doubleIt;
    }
    return digits.isNotEmpty && sum % 10 == 0;
  }

  PaymentCard copyWith({
    String? number,
    String? expiry,
    String? cvc,
    String? holderName,
  }) => PaymentCard(
    number: number ?? this.number,
    expiry: expiry ?? this.expiry,
    cvc: cvc ?? this.cvc,
    holderName: holderName ?? this.holderName,
  );

  /// Never prints the number or security code, so card details can't leak
  /// into logs.
  @override
  String toString() => 'PaymentCard(${brand.name} •••• $last4)';

  @override
  List<Object?> get props => [number, expiry, cvc, holderName];
}
