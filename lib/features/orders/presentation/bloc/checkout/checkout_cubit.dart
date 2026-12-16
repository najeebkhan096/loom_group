import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../../account/domain/entities/customer.dart';
import '../../../domain/entities/cart.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/payment_card.dart';
import '../../../domain/entities/shipping_address.dart';
import '../../../domain/entities/test_cards.dart';
import '../../../domain/usecases/place_order.dart';

part 'checkout_state.dart';

/// The checkout form: shipping address and card, then payment.
///
/// Field errors stay hidden until the first attempt to pay. Paying is
/// ignored while a payment is running, so a double tap can never charge
/// twice.
class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit({
    required PlaceOrder placeOrder,
    required Customer customer,
    DateTime Function()? clock,
  }) : _placeOrder = placeOrder,
       _customer = customer,
       _clock = clock ?? DateTime.now,
       super(
         CheckoutState(
           address: ShippingAddress(fullName: customer.name),
           now: (clock ?? DateTime.now)(),
         ),
       );

  final PlaceOrder _placeOrder;
  final Customer _customer;
  final DateTime Function() _clock;

  void addressChanged(ShippingAddress address) => _edit(address: address);

  void cardChanged(PaymentCard card) => _edit(card: card);

  /// Fills the card with a sandbox card: a valid expiry and security code,
  /// and the cardholder's name when they have one.
  void useTestCard(TestCard testCard) {
    final now = _clock();
    final brand = CardBrand.of(testCard.digits);
    _edit(
      card: PaymentCard(
        number: testCard.number,
        expiry: '12/${((now.year + 3) % 100).toString().padLeft(2, '0')}',
        cvc: brand.cvcLength == 4 ? '1234' : '123',
        holderName: state.card.holderName.isNotEmpty
            ? state.card.holderName
            : state.address.fullName,
      ),
    );
  }

  void _edit({ShippingAddress? address, PaymentCard? card}) {
    if (state.status != CheckoutStatus.editing) return;
    emit(
      state.copyWith(
        address: address,
        card: card,
        now: _clock(),
        failure: () => null,
      ),
    );
  }

  /// Validates, then charges the card and places the order for [cart].
  Future<void> pay(Cart cart) async {
    if (state.status != CheckoutStatus.editing) return;
    final now = _clock();
    final checked = state.copyWith(now: now, showErrors: true);
    if (checked.hasErrors) {
      emit(checked.copyWith(failure: () => null));
      return;
    }

    emit(checked.copyWith(status: CheckoutStatus.paying, failure: () => null));
    final result = await _placeOrder(
      customer: _customer,
      cart: cart,
      address: state.address,
      card: state.card,
    );
    if (isClosed) return;

    emit(switch (result) {
      Success(value: final order) => state.copyWith(
        status: CheckoutStatus.placed,
        order: order,
        // Nothing of the card is kept once it has been used.
        card: const PaymentCard(),
      ),
      FailureResult(:final failure) => state.copyWith(
        status: CheckoutStatus.editing,
        failure: () => failure,
      ),
    });
  }
}
