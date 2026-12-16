import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_totals.dart';
import '../../domain/entities/payment_card.dart';
import '../../domain/entities/shipping_address.dart';

/// The Firestore shape of an order, in `orders/{orderId}`:
///
/// ```json
/// {
///   "customerId": "uid", "customerEmail": "…",
///   "lines": [{"productId": 1, "title": "…", "imageUrl": "…",
///              "unitPriceCents": 28900, "quantity": 1}],
///   "itemCount": 1, "subtotalCents": 28900, "shippingCents": 0,
///   "totalCents": 28900, "currency": "USD",
///   "shippingAddress": {"fullName": "…", "phone": "…", "line1": "…",
///                       "line2": "", "city": "…", "postalCode": "…",
///                       "country": "…"},
///   "payment": {"brand": "visa", "last4": "4242", "transactionId": "…"},
///   "status": "paid", "createdAt": <timestamp>, "updatedAt": <timestamp>
/// }
/// ```
///
/// Amounts are whole cents. `itemCount` and `totalCents` are stored, not
/// only derived, so lists and the security rules can use them.
abstract final class OrderModel {
  static const String currency = 'USD';

  static Map<String, Object?> toJson(NewOrder order) => {
    'customerId': order.customerId,
    'customerEmail': order.customerEmail,
    'lines': [
      for (final line in order.lines)
        {
          'productId': line.productId,
          'title': line.title,
          'imageUrl': line.imageUrl,
          'unitPriceCents': line.unitPriceCents,
          'quantity': line.quantity,
        },
    ],
    'itemCount': order.itemCount,
    'subtotalCents': order.totals.subtotalCents,
    'shippingCents': order.totals.shippingCents,
    'totalCents': order.totals.totalCents,
    'currency': currency,
    'shippingAddress': _addressToJson(order.shippingAddress),
    'payment': {
      'brand': order.payment.brand.name,
      'last4': order.payment.last4,
      'transactionId': order.payment.transactionId,
    },
    'status': OrderStatus.paid.name,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Reads an order document. Throws a [DataParsingException] when it
  /// can't be an order.
  static Order fromJson(String id, Map<String, Object?> json) {
    final status = OrderStatus.parse(json['status']);
    final customerId = JsonReader.readString(json['customerId']);
    final rawLines = json['lines'];
    if (status == null || customerId.isEmpty || rawLines is! List) {
      throw DataParsingException('Order $id is malformed');
    }
    final lines = [
      for (final raw in rawLines)
        if (JsonReader.readObject(raw) case final line?)
          OrderLine(
            productId: JsonReader.readInt(line['productId']) ?? 0,
            title: JsonReader.readString(line['title']),
            imageUrl: JsonReader.readHttpUrl(line['imageUrl']),
            unitPriceCents: JsonReader.readInt(line['unitPriceCents']) ?? 0,
            quantity: JsonReader.readInt(line['quantity']) ?? 0,
          ),
    ];
    final address = JsonReader.readObject(json['shippingAddress']) ?? const {};
    final payment = JsonReader.readObject(json['payment']) ?? const {};
    final createdAt = _readTime(json['createdAt']);
    return Order(
      id: id,
      customerId: customerId,
      customerEmail: JsonReader.readString(json['customerEmail']),
      lines: List.unmodifiable(lines),
      totals: OrderTotals(
        subtotalCents: JsonReader.readInt(json['subtotalCents']) ?? 0,
        shippingCents: JsonReader.readInt(json['shippingCents']) ?? 0,
      ),
      shippingAddress: ShippingAddress(
        fullName: JsonReader.readString(address['fullName']),
        phone: JsonReader.readString(address['phone']),
        line1: JsonReader.readString(address['line1']),
        line2: JsonReader.readString(address['line2']),
        city: JsonReader.readString(address['city']),
        postalCode: JsonReader.readString(address['postalCode']),
        country: JsonReader.readString(address['country']),
      ),
      payment: PaymentSummary(
        brand: CardBrand.values.firstWhere(
          (brand) => brand.name == payment['brand'],
          orElse: () => CardBrand.unknown,
        ),
        last4: JsonReader.readString(payment['last4']),
        transactionId: JsonReader.readString(payment['transactionId']),
      ),
      status: status,
      createdAt: createdAt,
      updatedAt: json['updatedAt'] == null
          ? createdAt
          : _readTime(json['updatedAt']),
    );
  }

  static Map<String, Object?> _addressToJson(ShippingAddress address) => {
    'fullName': address.fullName,
    'phone': address.phone,
    'line1': address.line1,
    'line2': address.line2,
    'city': address.city,
    'postalCode': address.postalCode,
    'country': address.country,
  };

  /// A stored time. A server timestamp not yet confirmed reads as now.
  static DateTime _readTime(Object? value) => switch (value) {
    final Timestamp timestamp => timestamp.toDate(),
    final DateTime time => time,
    _ => DateTime.now(),
  };
}
