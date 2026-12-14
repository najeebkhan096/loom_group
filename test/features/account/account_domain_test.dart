import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/account/domain/entities/account_details.dart';
import 'package:loom_group/features/account/domain/entities/customer.dart';
import 'package:loom_group/features/account/domain/repositories/customer_auth_repository.dart';
import 'package:loom_group/features/account/domain/usecases/account_use_cases.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements CustomerAuthRepository {}

void main() {
  group('Customer', () {
    test('is shown by name, or else by email', () {
      expect(
        const Customer(id: '1', email: 'a@b.co', name: 'Sara').displayLabel,
        'Sara',
      );
      expect(const Customer(id: '1', email: 'a@b.co').displayLabel, 'a@b.co');
    });

    test('initial is the first whole character, upper-cased', () {
      expect(
        const Customer(id: '1', email: 'x@y.z', name: 'sara').initial,
        'S',
      );
      expect(
        const Customer(id: '1', email: 'x@y.z', name: '😀 Sam').initial,
        '😀',
      );
      expect(const Customer(id: '1', email: '').initial, '?');
    });
  });

  group('AccountDetails', () {
    test('signing in needs an email and a password', () {
      expect(const AccountDetails().validateForSignIn(), {
        AccountDetailsError.emailRequired,
        AccountDetailsError.passwordRequired,
      });
      expect(
        const AccountDetails(email: 'nope', password: 'x').validateForSignIn(),
        {AccountDetailsError.emailInvalid},
      );
      expect(
        const AccountDetails(
          email: ' a@b.co ',
          password: 'x',
        ).validateForSignIn(),
        isEmpty,
      );
    });

    test('creating an account also needs a name and a long password', () {
      expect(
        const AccountDetails(
          email: 'a@b.co',
          password: 'short',
        ).validateForRegistration(),
        {
          AccountDetailsError.nameRequired,
          AccountDetailsError.passwordTooShort,
        },
      );
      expect(
        AccountDetails(
          name: 'x' * 61,
          email: 'a@b.co',
          password: '12345678',
        ).validateForRegistration(),
        {AccountDetailsError.nameTooLong},
      );
      expect(
        const AccountDetails(
          name: 'Sara',
          email: 'a@b.co',
          password: '12345678',
        ).validateForRegistration(),
        isEmpty,
      );
    });

    test('normalizes name and email, never the password', () {
      final normalized = const AccountDetails(
        name: '  Sara   Khan ',
        email: ' a@b.co ',
        password: ' pass ',
      ).normalized();

      expect(normalized.name, 'Sara Khan');
      expect(normalized.email, 'a@b.co');
      expect(normalized.password, ' pass ');
    });

    test('never prints the password', () {
      expect(
        const AccountDetails(email: 'a@b.co', password: 'secret').toString(),
        isNot(contains('secret')),
      );
    });
  });

  group('use cases', () {
    late _MockRepository repository;

    setUpAll(() => registerFallbackValue(const AccountDetails()));
    setUp(() => repository = _MockRepository());

    test('invalid details never reach the backend', () async {
      expect(
        await SignInCustomer(repository)(const AccountDetails()),
        isA<FailureResult<Customer>>(),
      );
      expect(
        await RegisterCustomer(repository)(const AccountDetails()),
        isA<FailureResult<Customer>>(),
      );
      expect(
        await SendPasswordReset(repository)('not an email'),
        const FailureResult<void>(InvalidInputFailure('Invalid email')),
      );
      verifyZeroInteractions(repository);
    });

    test('valid details are sent normalized', () async {
      const customer = Customer(id: '1', email: 'a@b.co');
      when(
        () => repository.signInWithEmail(any()),
      ).thenAnswer((_) async => const Success(customer));
      when(
        () => repository.sendPasswordReset(any()),
      ).thenAnswer((_) async => const Success<void>(null));

      await SignInCustomer(repository)(
        const AccountDetails(email: ' a@b.co ', password: 'pw'),
      );
      await SendPasswordReset(repository)(' a@b.co ');

      verify(
        () => repository.signInWithEmail(
          const AccountDetails(email: 'a@b.co', password: 'pw'),
        ),
      ).called(1);
      verify(() => repository.sendPasswordReset('a@b.co')).called(1);
    });
  });
}
