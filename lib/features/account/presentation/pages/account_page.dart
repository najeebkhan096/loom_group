import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand_header.dart';
import '../../../../core/widgets/inline_message.dart';
import '../../domain/entities/account_details.dart';
import '../../domain/entities/customer.dart';
import '../bloc/account_form/account_form_cubit.dart';
import '../bloc/account_session/account_session_cubit.dart';
import '../widgets/account_button.dart';

/// Route entry for the account screen. Creates the form's cubit; the
/// session comes from above the router.
///
/// [onSignedIn] runs when the shopper signs in here, typically to return
/// to where they were. [onViewOrders], when given, adds a link to the
/// shopper's orders to the profile.
class AccountPage extends StatelessWidget {
  const AccountPage({
    required this.onBack,
    required this.onSignedIn,
    this.onViewOrders,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<Customer> onSignedIn;
  final VoidCallback? onViewOrders;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountFormCubit>(),
      child: AccountView(
        onBack: onBack,
        onSignedIn: onSignedIn,
        onViewOrders: onViewOrders,
      ),
    );
  }
}

/// The account screen: the profile when signed in, otherwise the sign-in
/// and create-account form. Reads [AccountSessionCubit] and
/// [AccountFormCubit].
class AccountView extends StatelessWidget {
  const AccountView({
    required this.onBack,
    required this.onSignedIn,
    this.onViewOrders,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<Customer> onSignedIn;
  final VoidCallback? onViewOrders;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accountTitle),
        leading: BackButton(onPressed: onBack),
      ),
      body: BlocConsumer<AccountSessionCubit, AccountSessionState>(
        listenWhen: (previous, current) =>
            previous is AccountSignedOut && current is AccountSignedIn,
        listener: (context, state) {
          if (state is AccountSignedIn) onSignedIn(state.customer);
        },
        builder: (context, state) => switch (state) {
          AccountRestoring() => Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.accountWorking,
            ),
          ),
          AccountSignedIn(:final customer) => _Profile(
            customer: customer,
            onViewOrders: onViewOrders,
          ),
          AccountSignedOut() => const _AccountForm(),
        },
      ),
    );
  }
}

/// Centres content in a readable column on large screens.
class _Body extends StatelessWidget {
  const _Body({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            gutter,
            AppSpacing.md,
            gutter,
            AppSpacing.xxl,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Profile extends StatefulWidget {
  const _Profile({required this.customer, this.onViewOrders});

  final Customer customer;
  final VoidCallback? onViewOrders;

  @override
  State<_Profile> createState() => _ProfileState();
}

class _ProfileState extends State<_Profile> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _signingOut = true);
    final failure = await context.read<AccountSessionCubit>().signOut();
    if (mounted) setState(() => _signingOut = false);
    messenger.showSnackBar(
      SnackBar(content: Text(failure?.message(l10n) ?? l10n.signedOutMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final customer = widget.customer;

    return _Body(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  AccountAvatar(initial: customer.initial, size: 64),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    customer.displayLabel,
                    style: textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  if (customer.name.isNotEmpty &&
                      customer.email.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      customer.email,
                      style: textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (widget.onViewOrders case final onViewOrders?) ...[
            FilledButton.icon(
              onPressed: onViewOrders,
              icon: const Icon(Icons.receipt_long_outlined, size: 20),
              label: Text(l10n.myOrdersTitle),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          OutlinedButton.icon(
            onPressed: _signingOut ? null : _signOut,
            icon: const Icon(Icons.logout_rounded, size: 20),
            label: Text(l10n.signOut),
          ),
        ],
      ),
    );
  }
}

class _AccountForm extends StatefulWidget {
  const _AccountForm();

  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscurePassword = true;

  AccountFormCubit get _cubit => context.read<AccountFormCubit>();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    TextInput.finishAutofillContext();
    unawaited(
      _cubit.submit(
        AccountDetails(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<AccountFormCubit, AccountFormState>(
      builder: (context, state) {
        final registering = state.mode == AccountFormMode.register;
        final enabled = !state.isBusy;

        return _Body(
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<AccountFormMode>(
                  segments: [
                    ButtonSegment(
                      value: AccountFormMode.signIn,
                      label: Text(l10n.accountSignInTab),
                    ),
                    ButtonSegment(
                      value: AccountFormMode.register,
                      label: Text(l10n.accountRegisterTab),
                    ),
                  ],
                  selected: {state.mode},
                  showSelectedIcon: false,
                  onSelectionChanged: enabled
                      ? (selection) => _cubit.modeChanged(selection.single)
                      : null,
                ),
                const SizedBox(height: AppSpacing.xl),
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: LoomMark(size: 40),
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  header: true,
                  child: Text(
                    registering
                        ? l10n.accountRegisterHeading
                        : l10n.accountSignInHeading,
                    style: textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  registering
                      ? l10n.accountRegisterSubtitle
                      : l10n.accountSignInSubtitle,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (registering) ...[
                  TextField(
                    controller: _name,
                    enabled: enabled,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) =>
                        _cubit.fieldEdited(AccountFieldErrors.name),
                    decoration: InputDecoration(
                      labelText: l10n.nameLabel,
                      errorText: state
                          .errorFor(AccountFieldErrors.name)
                          ?.message(l10n),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                TextField(
                  controller: _email,
                  enabled: enabled,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) =>
                      _cubit.fieldEdited(AccountFieldErrors.email),
                  decoration: InputDecoration(
                    labelText: l10n.emailLabel,
                    errorText: state
                        .errorFor(AccountFieldErrors.email)
                        ?.message(l10n),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _password,
                  enabled: enabled,
                  obscureText: _obscurePassword,
                  autofillHints: [
                    if (registering)
                      AutofillHints.newPassword
                    else
                      AutofillHints.password,
                  ],
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) =>
                      _cubit.fieldEdited(AccountFieldErrors.password),
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: l10n.passwordLabel,
                    helperText: registering
                        ? l10n.passwordHint(AccountDetails.minPasswordLength)
                        : null,
                    errorText: state
                        .errorFor(AccountFieldErrors.password)
                        ?.message(l10n),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? l10n.showPassword
                          : l10n.hidePassword,
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                if (!registering)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: enabled
                          ? () => unawaited(_cubit.resetPassword(_email.text))
                          : null,
                      child: Text(l10n.forgotPassword),
                    ),
                  )
                else
                  const SizedBox(height: AppSpacing.md),
                if (state.failure case final failure?) ...[
                  InlineMessage(
                    message: failure.message(l10n),
                    tone: InlineMessageTone.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (state.resetSentTo case final email?) ...[
                  InlineMessage(message: l10n.passwordResetSent(email)),
                  const SizedBox(height: AppSpacing.md),
                ],
                FilledButton(
                  onPressed: enabled ? _submit : null,
                  child: state.status == AccountFormStatus.submitting
                      ? _Spinner(label: l10n.accountWorking)
                      : Text(
                          registering
                              ? l10n.createAccountButton
                              : l10n.signInButton,
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: Text(
                        l10n.signInDivider,
                        style: textTheme.labelSmall,
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: enabled
                      ? () => unawaited(_cubit.continueWithGoogle())
                      : null,
                  icon: state.status == AccountFormStatus.googleInProgress
                      ? _Spinner(label: l10n.accountWorking, dark: true)
                      : const _GoogleMark(),
                  label: Text(l10n.continueWithGoogle),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.accountBrowsingNote,
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({required this.label, this.dark = false});

  final String label;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: dark ? AppColors.ink : Theme.of(context).colorScheme.onPrimary,
        semanticsLabel: label,
      ),
    );
  }
}

/// A plain "G" in Google's blue. Drawn rather than bundled, so the app ships
/// no third-party artwork.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontWeight: FontWeight.w800,
          fontSize: 18,
          height: 1,
        ),
      ),
    );
  }
}

extension on AccountDetailsError {
  String message(AppLocalizations l10n) => switch (this) {
    AccountDetailsError.nameRequired => l10n.nameRequired,
    AccountDetailsError.nameTooLong => l10n.nameTooLong(
      AccountDetails.maxNameLength,
    ),
    AccountDetailsError.emailRequired => l10n.emailRequired,
    AccountDetailsError.emailInvalid => l10n.emailInvalid,
    AccountDetailsError.passwordRequired => l10n.passwordRequired,
    AccountDetailsError.passwordTooShort => l10n.passwordTooShort(
      AccountDetails.minPasswordLength,
    ),
  };
}
