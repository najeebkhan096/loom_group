import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/inline_message.dart';
import '../../../account/domain/entities/customer.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_totals.dart';
import '../../domain/entities/payment_card.dart';
import '../../domain/entities/shipping_address.dart';
import '../../domain/entities/test_cards.dart';
import '../bloc/cart/cart_cubit.dart';
import '../bloc/checkout/checkout_cubit.dart';
import '../widgets/card_input_formatters.dart';
import '../widgets/order_widgets.dart';
import '../widgets/payment_card_preview.dart';

/// Route entry for checkout, for a signed-in [customer]. Pays for the
/// app's cart.
class CheckoutPage extends StatelessWidget {
  const CheckoutPage({
    required this.customer,
    required this.onBack,
    required this.onViewOrders,
    required this.onContinueShopping,
    super.key,
  });

  final Customer customer;
  final VoidCallback onBack;
  final ValueChanged<Order> onViewOrders;
  final VoidCallback onContinueShopping;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CheckoutCubit(placeOrder: sl(), customer: customer),
      child: CheckoutView(
        onBack: onBack,
        onViewOrders: onViewOrders,
        onContinueShopping: onContinueShopping,
      ),
    );
  }
}

/// The checkout UI. Reads [CheckoutCubit] and [CartCubit].
class CheckoutView extends StatefulWidget {
  const CheckoutView({
    required this.onBack,
    required this.onViewOrders,
    required this.onContinueShopping,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<Order> onViewOrders;
  final VoidCallback onContinueShopping;

  static const double twoColumnBreakpoint = 880;

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvc = TextEditingController();
  final _holder = TextEditingController();

  CheckoutCubit get _cubit => context.read<CheckoutCubit>();

  @override
  void dispose() {
    for (final controller in [_number, _expiry, _cvc, _holder]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _cardChanged() => _cubit.cardChanged(
    PaymentCard(
      number: _number.text,
      expiry: _expiry.text,
      cvc: _cvc.text,
      holderName: _holder.text,
    ),
  );

  void _useTestCard(TestCard card) {
    _cubit.useTestCard(card);
    final filled = _cubit.state.card;
    _number.text = filled.number;
    _expiry.text = filled.expiry;
    _cvc.text = filled.cvc;
    _holder.text = filled.holderName;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listenWhen: (previous, current) =>
          previous.status != CheckoutStatus.placed &&
          current.status == CheckoutStatus.placed,
      listener: (context, state) => context.read<CartCubit>().clear(),
      builder: (context, state) {
        final order = state.order;
        if (state.status == CheckoutStatus.placed && order != null) {
          return _OrderPlacedView(
            order: order,
            onViewOrders: () => widget.onViewOrders(order),
            onContinueShopping: widget.onContinueShopping,
          );
        }
        final cart = context.watch<CartCubit>().state;
        final totals = OrderTotals.forSubtotal(cart.subtotalCents);
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.checkoutTitle),
            leading: IconButton(
              tooltip: l10n.back,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: state.isPaying ? null : widget.onBack,
            ),
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final wide =
                  constraints.maxWidth >= CheckoutView.twoColumnBreakpoint;
              final form = _form(context, state);
              final summary = _SummaryCard(cart: cart, totals: totals);
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: form),
                              const SizedBox(width: AppSpacing.xl),
                              Expanded(flex: 2, child: summary),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              summary,
                              const SizedBox(height: AppSpacing.md),
                              form,
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: FilledButton.icon(
                onPressed: state.isPaying || cart.isEmpty
                    ? null
                    : () => _cubit.pay(cart),
                icon: state.isPaying
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onInk,
                          semanticsLabel: l10n.processingPayment,
                        ),
                      )
                    : const Icon(Icons.lock_outline_rounded, size: 18),
                label: Text(
                  l10n.payButton(formatCents(context, totals.totalCents)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _form(BuildContext context, CheckoutState state) {
    final l10n = context.l10n;
    final locked = state.isPaying;
    final addressErrors = state.visibleAddressErrors;
    final cardErrors = state.visibleCardErrors;

    String? addressError(AddressField field) => switch (addressErrors[field]) {
      null => null,
      AddressError.required => l10n.fieldRequired,
      AddressError.tooLong => l10n.fieldTooLong(ShippingAddress.maxLength),
      AddressError.invalidPhone => l10n.invalidPhone,
    };

    String? cardError(CardField field) => switch (cardErrors[field]) {
      null => null,
      CardError.required => l10n.fieldRequired,
      CardError.invalidNumber => l10n.cardInvalidNumber,
      CardError.invalidExpiry => l10n.cardInvalidExpiry,
      CardError.expired => l10n.cardExpired,
      CardError.invalidCvc => l10n.cardInvalidCvc(state.card.brand.cvcLength),
    };

    Widget addressField(
      AddressField field,
      String label,
      String initial,
      ShippingAddress Function(String value) update, {
      TextInputType? keyboard,
      Iterable<String>? autofill,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextFormField(
        initialValue: initial,
        enabled: !locked,
        keyboardType: keyboard,
        autofillHints: autofill,
        textInputAction: TextInputAction.next,
        onChanged: (value) => _cubit.addressChanged(update(value)),
        decoration: InputDecoration(
          labelText: label,
          errorText: addressError(field),
        ),
      ),
    );

    final address = state.address;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.failure case final failure?) ...[
          InlineMessage(
            message: failure.message(l10n),
            tone: InlineMessageTone.error,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _Section(
          title: l10n.shippingSection,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                addressField(
                  AddressField.fullName,
                  l10n.fieldFullName,
                  address.fullName,
                  (v) => _cubit.state.address.copyWith(fullName: v),
                  autofill: const [AutofillHints.name],
                ),
                addressField(
                  AddressField.phone,
                  l10n.fieldPhone,
                  address.phone,
                  (v) => _cubit.state.address.copyWith(phone: v),
                  keyboard: TextInputType.phone,
                  autofill: const [AutofillHints.telephoneNumber],
                ),
                addressField(
                  AddressField.line1,
                  l10n.fieldAddressLine1,
                  address.line1,
                  (v) => _cubit.state.address.copyWith(line1: v),
                  keyboard: TextInputType.streetAddress,
                  autofill: const [AutofillHints.streetAddressLine1],
                ),
                addressField(
                  AddressField.line2,
                  l10n.fieldAddressLine2,
                  address.line2,
                  (v) => _cubit.state.address.copyWith(line2: v),
                  autofill: const [AutofillHints.streetAddressLine2],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: addressField(
                        AddressField.city,
                        l10n.fieldCity,
                        address.city,
                        (v) => _cubit.state.address.copyWith(city: v),
                        autofill: const [AutofillHints.addressCity],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: addressField(
                        AddressField.postalCode,
                        l10n.fieldPostalCode,
                        address.postalCode,
                        (v) => _cubit.state.address.copyWith(postalCode: v),
                        autofill: const [AutofillHints.postalCode],
                      ),
                    ),
                  ],
                ),
                addressField(
                  AddressField.country,
                  l10n.fieldCountry,
                  address.country,
                  (v) => _cubit.state.address.copyWith(country: v),
                  autofill: const [AutofillHints.countryName],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _Section(
          title: l10n.paymentSection,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: PaymentCardPreview(card: state.card),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _TestCardsPanel(
                enabled: !locked,
                selectedDigits: state.card.digits,
                onSelected: _useTestCard,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _number,
                enabled: !locked,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.creditCardNumber],
                inputFormatters: const [CardNumberFormatter()],
                onChanged: (_) => _cardChanged(),
                decoration: InputDecoration(
                  labelText: l10n.fieldCardNumber,
                  errorText: cardError(CardField.number),
                  prefixIcon: const Icon(Icons.credit_card_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _expiry,
                      enabled: !locked,
                      keyboardType: TextInputType.number,
                      autofillHints: const [
                        AutofillHints.creditCardExpirationDate,
                      ],
                      inputFormatters: const [CardExpiryFormatter()],
                      onChanged: (_) => _cardChanged(),
                      decoration: InputDecoration(
                        labelText: l10n.fieldExpiry,
                        errorText: cardError(CardField.expiry),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _cvc,
                      enabled: !locked,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      autofillHints: const [
                        AutofillHints.creditCardSecurityCode,
                      ],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      onChanged: (_) => _cardChanged(),
                      decoration: InputDecoration(
                        labelText: l10n.fieldCvc,
                        errorText: cardError(CardField.cvc),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _holder,
                enabled: !locked,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.creditCardName],
                onChanged: (_) => _cardChanged(),
                decoration: InputDecoration(
                  labelText: l10n.fieldCardHolder,
                  errorText: cardError(CardField.holderName),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 16,
                    color: AppColors.inkTertiary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.securePaymentNote,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.cart, required this.totals});

  final Cart cart;
  final OrderTotals totals;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: context.l10n.orderSummary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in cart.lines)
            OrderLineTile(line: OrderLine.fromCartLine(line)),
          const SizedBox(height: AppSpacing.sm),
          OrderTotalsTable(totals: totals),
        ],
      ),
    );
  }
}

/// The sandbox cards, each with what paying with it does. Tapping one
/// fills the card form.
class _TestCardsPanel extends StatelessWidget {
  const _TestCardsPanel({
    required this.enabled,
    required this.selectedDigits,
    required this.onSelected,
  });

  final bool enabled;
  final String selectedDigits;
  final ValueChanged<TestCard> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E6),
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: const Color(0xFFF0D9A0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.science_outlined,
                  size: 18,
                  color: Color(0xFF8A5A00),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(l10n.testModeTitle, style: textTheme.labelLarge),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.testModeMessage, style: textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final card in TestCard.all)
                  ActionChip(
                    avatar: Icon(
                      card.succeeds
                          ? Icons.check_circle_outline_rounded
                          : Icons.block_rounded,
                      size: 16,
                      color: card.succeeds
                          ? const Color(0xFF1F6B3A)
                          : AppColors.error,
                    ),
                    label: Text(
                      '•••• ${card.digits.substring(card.digits.length - 4)} · '
                      '${_outcome(context, card)}',
                    ),
                    tooltip: card.number,
                    side: BorderSide(
                      color: card.digits == selectedDigits
                          ? AppColors.ink
                          : AppColors.border,
                    ),
                    onPressed: enabled ? () => onSelected(card) : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _outcome(BuildContext context, TestCard card) {
    final l10n = context.l10n;
    return switch (card.outcome) {
      null => l10n.testCardSucceeds,
      PaymentDeclineReason.declined => l10n.testCardDeclined,
      PaymentDeclineReason.insufficientFunds => l10n.testCardNoFunds,
      PaymentDeclineReason.expiredCard => l10n.testCardExpired,
      PaymentDeclineReason.incorrectCvc => l10n.testCardWrongCvc,
      PaymentDeclineReason.processingError => l10n.testCardError,
    };
  }
}

/// Shown once the order is placed and paid.
class _OrderPlacedView extends StatelessWidget {
  const _OrderPlacedView({
    required this.order,
    required this.onViewOrders,
    required this.onContinueShopping,
  });

  final Order order;
  final VoidCallback onViewOrders;
  final VoidCallback onContinueShopping;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE5F4EA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 44,
                      color: Color(0xFF1F6B3A),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      l10n.orderPlacedTitle,
                      style: textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.orderPlacedMessage(order.number),
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  OrderTotalsTable(totals: order.totals),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onViewOrders,
                      child: Text(l10n.viewMyOrders),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onContinueShopping,
                      child: Text(l10n.continueShopping),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
