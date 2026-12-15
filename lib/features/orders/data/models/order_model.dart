import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_totals.dart';
import '../../domain/entities/shipping_address.dart';
import 'order_codecs.dart';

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
///   "status": "placed",
///   "statusTimes": {"placed": <timestamp>, "processing": <timestamp>, …},
///   "createdAt": <timestamp>, "updatedAt": <timestamp>
/// }
/// ```
///
/// `statusTimes` records when the order reached each status: its tracking
/// history. Statuses and card brands are stored with the stable keys of
/// [OrderStatusCodec] and [CardBrandCodec].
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
      'brand': CardBrandCodec.encode(order.payment.brand),
      'last4': order.payment.last4,
      'transactionId': order.payment.transactionId,
    },
    'status': OrderStatusCodec.encode(OrderStatus.placed),
    'statusTimes': {
      OrderStatusCodec.encode(OrderStatus.placed): FieldValue.serverTimestamp(),
    },
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// The fields that move a stored order to [status], stamping when.
  static Map<String, Object?> statusUpdate(OrderStatus status) {
    final key = OrderStatusCodec.encode(status);
    return {
      'status': key,
      'statusTimes.$key': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Reads an order document. Throws a [DataParsingException] when it
  /// can't be an order.
  static Order fromJson(String id, Map<String, Object?> json) {
    final status = OrderStatusCodec.decode(json['status']);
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
        brand: CardBrandCodec.decode(payment['brand']),
        last4: JsonReader.readString(payment['last4']),
        transactionId: JsonReader.readString(payment['transactionId']),
      ),
      status: status,
      createdAt: createdAt,
      updatedAt: json['updatedAt'] == null
          ? createdAt
          : _readTime(json['updatedAt']),
      statusTimes: _readStatusTimes(json['statusTimes'], createdAt),
    );
  }

  /// Reads the tracking history. Orders from before it was kept know only
  /// when they were placed.
  static Map<OrderStatus, DateTime> _readStatusTimes(
    Object? value,
    DateTime createdAt,
  ) {
    final times = <OrderStatus, DateTime>{OrderStatus.placed: createdAt};
    if (JsonReader.readObject(value) case final stored?) {
      for (final MapEntry(:key, :value) in stored.entries) {
        if (OrderStatusCodec.decode(key) case final status?) {
          times[status] = _readTime(value);
        }
      }
    }
    return times;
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
