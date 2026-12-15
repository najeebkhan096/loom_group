part of 'checkout_cubit.dart';

enum CheckoutStatus { editing, paying, placed }

class CheckoutState extends Equatable {
  const CheckoutState({
    required this.now,
    this.address = const ShippingAddress(),
    this.card = const PaymentCard(),
    this.status = CheckoutStatus.editing,
    this.showErrors = false,
    this.failure,
    this.order,
  });

  final ShippingAddress address;
  final PaymentCard card;
  final CheckoutStatus status;

  /// The time card expiry is checked against.
  final DateTime now;

  final bool showErrors;

  /// Why the last payment failed: a declined card, or a backend problem.
  final Failure? failure;

  /// The placed order, once [status] is `placed`.
  final Order? order;

  Map<AddressField, AddressError> get addressErrors => address.validate();

  Map<CardField, CardError> get cardErrors => card.validate(now);

  bool get hasErrors => addressErrors.isNotEmpty || cardErrors.isNotEmpty;

  Map<AddressField, AddressError> get visibleAddressErrors =>
      showErrors ? addressErrors : const {};

  Map<CardField, CardError> get visibleCardErrors =>
      showErrors ? cardErrors : const {};

  bool get isPaying => status == CheckoutStatus.paying;

  CheckoutState copyWith({
    ShippingAddress? address,
    PaymentCard? card,
    CheckoutStatus? status,
    DateTime? now,
    bool? showErrors,
    Failure? Function()? failure,
    Order? order,
  }) => CheckoutState(
    address: address ?? this.address,
    card: card ?? this.card,
    status: status ?? this.status,
    now: now ?? this.now,
    showErrors: showErrors ?? this.showErrors,
    failure: failure != null ? failure() : this.failure,
    order: order ?? this.order,
  );

  @override
  List<Object?> get props => [
    address,
    card,
    status,
    now,
    showErrors,
    failure,
    order,
  ];
}
