import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/admin_auth/data/repositories/unconnected_admin_auth_repository.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_credentials.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_user.dart';
import 'package:loom_group/features/admin_auth/domain/repositories/admin_auth_repository.dart';
import 'package:loom_group/features/admin_auth/domain/usecases/sign_in_admin.dart';
import 'package:loom_group/features/admin_auth/domain/usecases/sign_out_admin.dart';
import 'package:loom_group/features/admin_auth/domain/usecases/watch_admin_user.dart';
import 'package:mocktail/mocktail.dart';

class _MockAdminAuthRepository extends Mock implements AdminAuthRepository {}

const _valid = AdminCredentials(email: 'ops@loom.test', password: 'secret');
const _admin = AdminUser(id: 'u1', email: 'ops@loom.test');

void main() {
  setUpAll(() => registerFallbackValue(_valid));

  group('AdminCredentials', () {
    test('accepts a plausible email and any non-empty password', () {
      expect(_valid.validate(), isEmpty);
      expect(
        const AdminCredentials(email: 'a@b.co', password: ' ').validate(),
        isEmpty,
      );
    });

    test('reports each missing or malformed field', () {
      expect(const AdminCredentials(email: '  ', password: '').validate(), {
        CredentialsError.emailRequired,
        CredentialsError.passwordRequired,
      });
      for (final email in [
        'ops',
        'ops@',
        '@loom.test',
        'ops@loom',
        'o ps@x.y',
      ]) {
        expect(AdminCredentials(email: email, password: 'x').validate(), {
          CredentialsError.emailInvalid,
        }, reason: email);
      }
    });

    test('normalizing trims the email but never the password', () {
      final normalized = const AdminCredentials(
        email: '  ops@loom.test ',
        password: ' pass ',
      ).normalized();

      expect(normalized.email, 'ops@loom.test');
      expect(normalized.password, ' pass ');
    });

    test('never prints the password', () {
      expect(_valid.toString(), isNot(contains('secret')));
      expect(_valid.toString(), contains('ops@loom.test'));
    });
  });

  test('AdminUser is shown by name, or else by email', () {
    expect(_admin.displayLabel, 'ops@loom.test');
    expect(
      const AdminUser(id: 'u1', email: 'a@b.co', name: 'Sam').displayLabel,
      'Sam',
    );
  });

  group('use cases', () {
    late _MockAdminAuthRepository repository;

    setUp(() => repository = _MockAdminAuthRepository());

    test(
      'SignInAdmin sends normalized credentials to the repository',
      () async {
        when(
          () => repository.signIn(any()),
        ).thenAnswer((_) async => const Success(_admin));

        final result = await SignInAdmin(repository)(
          const AdminCredentials(email: ' ops@loom.test ', password: 'secret'),
        );

        expect(result, const Success(_admin));
        verify(() => repository.signIn(_valid)).called(1);
      },
    );

    test(
      'SignInAdmin rejects invalid input without calling the backend',
      () async {
        final result = await SignInAdmin(repository)(
          const AdminCredentials(email: 'nope', password: ''),
        );

        expect(result.isFailure, isTrue);
        expect(
          (result as FailureResult<AdminUser>).failure,
          isA<InvalidInputFailure>(),
        );
        verifyNever(() => repository.signIn(any()));
      },
    );

    test(
      'SignOutAdmin and WatchAdminUser delegate to the repository',
      () async {
        when(
          () => repository.signOut(),
        ).thenAnswer((_) async => const Success<void>(null));
        when(
          () => repository.watchCurrentUser(),
        ).thenAnswer((_) => Stream.value(_admin));

        expect((await SignOutAdmin(repository)()).isSuccess, isTrue);
        expect(await WatchAdminUser(repository)().first, _admin);
      },
    );
  });

  group('UnconnectedAdminAuthRepository', () {
    const repository = UnconnectedAdminAuthRepository();

    test('reports nobody signed in', () async {
      expect(await repository.watchCurrentUser().toList(), [null]);
    });

    test('cannot sign anyone in, and says why', () async {
      final result = await repository.signIn(_valid);

      expect(
        (result as FailureResult<AdminUser>).failure,
        isA<BackendUnavailableFailure>(),
      );
    });

    test('signing out succeeds', () async {
      expect((await repository.signOut()).isSuccess, isTrue);
    });
  });
}
