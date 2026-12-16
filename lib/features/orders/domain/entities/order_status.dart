/// Where an order is in its life, from checkout to the customer's door.
///
/// Orders are created [placed], once the card has been charged. The happy
/// path is [journey]; an order can be [cancelled], with a full refund,
/// until it leaves the warehouse.
enum OrderStatus {
  /// Paid, and waiting for the store to start on it.
  placed,

  /// The store is picking and packing the items.
  processing,

  /// Handed to the courier.
  dispatched,

  /// With the courier, on the way to the customer today.
  outForDelivery,

  /// Received by the customer. Final.
  delivered,

  /// Stopped and refunded in full. Final.
  cancelled;

  /// The steps a successful order passes through, in order.
  static const List<OrderStatus> journey = [
    placed,
    processing,
    dispatched,
    outForDelivery,
    delivered,
  ];

  /// The statuses an admin may move an order to from this one.
  ///
  /// A dispatched parcel may be delivered without an "out for delivery"
  /// scan, as couriers sometimes skip it.
  List<OrderStatus> get nextStatuses => switch (this) {
    placed => const [processing, cancelled],
    processing => const [dispatched, cancelled],
    dispatched => const [outForDelivery, delivered],
    outForDelivery => const [delivered],
    delivered || cancelled => const [],
  };

  bool canMoveTo(OrderStatus next) => nextStatuses.contains(next);

  /// Whether nothing can happen to the order any more.
  bool get isFinal => nextStatuses.isEmpty;

  /// Whether the order can still be stopped: it hasn't left the warehouse.
  bool get isCancellable => canMoveTo(cancelled);

  /// How far along [journey] the order is: 0 when placed, 4 when
  /// delivered, -1 when cancelled.
  int get step => journey.indexOf(this);
}
