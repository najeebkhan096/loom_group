import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/backend_capabilities.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand_header.dart';
import '../../../../core/widgets/inline_message.dart';
import '../../domain/entities/admin_credentials.dart';
import '../bloc/admin_session/admin_session_cubit.dart';
import '../bloc/sign_in/sign_in_cubit.dart';
import '../widgets/sign_in_backdrop.dart';

/// Route entry for the admin sign-in page.
class SignInPage extends StatelessWidget {
  const SignInPage({required this.capabilities, super.key});

  final BackendCapabilities capabilities;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SignInCubit>(),
      child: SignInView(capabilities: capabilities),
    );
  }
}

/// The sign-in form. Reads [SignInCubit] and [AdminSessionCubit] from the
/// context.
class SignInView extends StatefulWidget {
  const SignInView({required this.capabilities, super.key});

  final BackendCapabilities capabilities;

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    TextInput.finishAutofillContext(shouldSave: false);
    context.read<SignInCubit>().submit(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final capabilities = widget.capabilities;

    return Scaffold(
      body: SignInBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.lgAll,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: BlocBuilder<SignInCubit, SignInState>(
                      builder: (context, state) => AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: LoomMark(size: 44),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.signInTitle,
                                style: textTheme.titleLarge,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              l10n.signInSubtitle,
                              style: textTheme.bodySmall,
                            ),
                            if (!capabilities.supportsSignIn) ...[
                              const SizedBox(height: AppSpacing.lg),
                              InlineMessage(
                                message: l10n.signInUnavailableNotice,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xl),
                            TextField(
                              controller: _email,
                              enabled: !state.isLocked,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [
                                AutofillHints.username,
                                AutofillHints.email,
                              ],
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) =>
                                  context.read<SignInCubit>().emailEdited(),
                              decoration: InputDecoration(
                                labelText: l10n.emailLabel,
                                errorText: state.emailError?.message(l10n),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextField(
                              controller: _password,
                              enabled: !state.isLocked,
                              obscureText: _obscurePassword,
                              autofillHints: const [AutofillHints.password],
                              autocorrect: false,
                              enableSuggestions: false,
                              textInputAction: TextInputAction.done,
                              onChanged: (_) =>
                                  context.read<SignInCubit>().passwordEdited(),
                              onSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: l10n.passwordLabel,
                                errorText: state.passwordError?.message(l10n),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? l10n.showPassword
                                      : l10n.hidePassword,
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                            ),
                            if (state.failure case final failure?) ...[
                              const SizedBox(height: AppSpacing.md),
                              InlineMessage(
                                message: failure.message(l10n),
                                tone: InlineMessageTone.error,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xl),
                            FilledButton(
                              onPressed: state.isLocked ? null : _submit,
                              child: state.isSubmitting
                                  ? SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onPrimary,
                                        semanticsLabel: l10n.loadingAdmin,
                                      ),
                                    )
                                  : Text(l10n.signInButton),
                            ),
                            if (capabilities.allowsPreview) ...[
                              const SizedBox(height: AppSpacing.lg),
                              _OrDivider(label: l10n.signInDivider),
                              const SizedBox(height: AppSpacing.lg),
                              OutlinedButton(
                                onPressed: () => context
                                    .read<AdminSessionCubit>()
                                    .startPreview(),
                                child: Text(l10n.continueInPreview),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(label, style: Theme.of(context).textTheme.labelSmall),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

extension on CredentialsError {
  String message(AppLocalizations l10n) => switch (this) {
    CredentialsError.emailRequired => l10n.emailRequired,
    CredentialsError.emailInvalid => l10n.emailInvalid,
    CredentialsError.passwordRequired => l10n.passwordRequired,
  };
}
