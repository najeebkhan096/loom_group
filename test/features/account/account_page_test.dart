import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/account/domain/entities/account_details.dart';
import 'package:loom_group/features/account/domain/entities/customer.dart';
import 'package:loom_group/features/account/domain/repositories/customer_auth_repository.dart';
import 'package:loom_group/features/account/domain/usecases/account_use_cases.dart';
import 'package:loom_group/features/account/presentation/bloc/account_form/account_form_cubit.dart';
import 'package:loom_group/features/account/presentation/bloc/account_session/account_session_cubit.dart';
import 'package:loom_group/features/account/presentation/pages/account_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';

class _MockRepository extends Mock implements CustomerAuthRepository {}

const _customer = Customer(id: 'u1', email: 'sara@loom.test', name: 'Sara');

void main() {
  late _MockRepository repository;
  late StreamController<Customer?> changes;
  late List<Customer> signedIn;

  setUpAll(() => registerFallbackValue(const AccountDetails()));

  setUp(() {
    repository = _MockRepository();
    changes = StreamController<Customer?>.broadcast();
    signedIn = [];
    when(() => repository.watchCustomer()).thenAnswer((_) => changes.stream);
  });
  tearDown(() => changes.close());

  Future<void> pumpAccount(WidgetTester tester) async {
    tester.setScreenSize(const Size(400, 1000));
    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AccountSessionCubit(
              watchCustomer: WatchCustomer(repository),
              signOutCustomer: SignOutCustomer(repository),
            ),
          ),
          BlocProvider(
            create: (_) => AccountFormCubit(
              signInCustomer: SignInCustomer(repository),
              registerCustomer: RegisterCustomer(repository),
              signInWithGoogle: SignInWithGoogle(repository),
              sendPasswordReset: SendPasswordReset(repository),
            ),
          ),
        ],
        child: AccountView(onBack: () {}, onSignedIn: signedIn.add),
      ),
    );
  }

  Future<void> emitSession(WidgetTester tester, Customer? customer) async {
    changes.add(customer);
    await tester.pumpAndSettle();
  }

  testWidgets('signed out: shows the sign-in form with Google', (tester) async {
    await pumpAccount(tester);
    await emitSession(tester, null);

    expect(find.text(testL10n.accountSignInHeading), findsOneWidget);
    expect(find.text(testL10n.continueWithGoogle), findsOneWidget);
    expect(find.text(testL10n.forgotPassword), findsOneWidget);
    expect(find.text(testL10n.nameLabel), findsNothing);
  });

  testWidgets('validates before submitting', (tester) async {
    await pumpAccount(tester);
    await emitSession(tester, null);

    await tester.tap(find.widgetWithText(FilledButton, testL10n.signInButton));
    await tester.pump();

    expect(find.text(testL10n.emailRequired), findsOneWidget);
    expect(find.text(testL10n.passwordRequired), findsOneWidget);
    verifyNever(() => repository.signInWithEmail(any()));
  });

  testWidgets('create account mode asks for a name and a longer password', (
    tester,
  ) async {
    await pumpAccount(tester);
    await emitSession(tester, null);

    await tester.tap(find.text(testL10n.accountRegisterTab));
    await tester.pumpAndSettle();

    expect(find.text(testL10n.accountRegisterHeading), findsOneWidget);
    expect(find.text(testL10n.nameLabel), findsOneWidget);
    expect(find.text(testL10n.passwordHint(8)), findsOneWidget);
    expect(find.text(testL10n.forgotPassword), findsNothing);
  });

  testWidgets('signing in reports the customer to the page owner', (
    tester,
  ) async {
    when(() => repository.signInWithEmail(any())).thenAnswer((_) async {
      changes.add(_customer);
      return const Success(_customer);
    });
    await pumpAccount(tester);
    await emitSession(tester, null);

    await tester.enterText(
      find.widgetWithText(TextField, testL10n.emailLabel),
      'sara@loom.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, testL10n.passwordLabel),
      'pw',
    );
    await tester.tap(find.widgetWithText(FilledButton, testL10n.signInButton));
    await tester.pumpAndSettle();

    expect(signedIn, [_customer]);
    expect(find.text('Sara'), findsOneWidget);
  });

  testWidgets('shows a rejected sign-in', (tester) async {
    when(
      () => repository.signInWithEmail(any()),
    ).thenAnswer((_) async => const FailureResult(InvalidCredentialsFailure()));
    await pumpAccount(tester);
    await emitSession(tester, null);

    await tester.enterText(
      find.widgetWithText(TextField, testL10n.emailLabel),
      'sara@loom.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, testL10n.passwordLabel),
      'wrong',
    );
    await tester.tap(find.widgetWithText(FilledButton, testL10n.signInButton));
    await tester.pumpAndSettle();

    expect(find.text(testL10n.errorInvalidCredentials), findsOneWidget);
  });

  testWidgets('signed in: shows the profile and signs out', (tester) async {
    when(() => repository.signOut()).thenAnswer((_) async {
      changes.add(null);
      return const Success<void>(null);
    });
    await pumpAccount(tester);
    await emitSession(tester, _customer);

    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('sara@loom.test'), findsOneWidget);

    await tester.tap(find.text(testL10n.signOut));
    await tester.pumpAndSettle();

    expect(find.text(testL10n.signedOutMessage), findsOneWidget);
    expect(find.text(testL10n.accountSignInHeading), findsOneWidget);
    expect(signedIn, isEmpty);
  });
}
