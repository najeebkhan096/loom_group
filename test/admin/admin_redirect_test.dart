import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/admin/routing/admin_redirect.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_user.dart';
import 'package:loom_group/features/admin_auth/presentation/bloc/admin_session/admin_session_cubit.dart';

void main() {
  const signedIn = AdminSignedIn(AdminUser(id: 'u1', email: 'a@b.co'));
  String? redirect(AdminSessionState session, String location) =>
      adminRedirect(session, Uri.parse(location));

  group('while restoring the session', () {
    const restoring = AdminSessionRestoring();

    test('waits on the loading page, remembering the destination', () {
      expect(
        redirect(restoring, '/products/3/edit'),
        '/loading?from=%2Fproducts%2F3%2Fedit',
      );
      expect(redirect(restoring, '/loading'), isNull);
    });
  });

  group('when signed out', () {
    const signedOut = AdminSignedOut();

    test('sends every page to sign-in, remembering it', () {
      expect(redirect(signedOut, '/products'), '/sign-in?from=%2Fproducts');
      expect(redirect(signedOut, '/'), '/sign-in');
      expect(redirect(signedOut, '/sign-in'), isNull);
    });

    test('carries the destination over from the loading page', () {
      expect(
        redirect(signedOut, '/loading?from=%2Fproducts'),
        '/sign-in?from=%2Fproducts',
      );
    });

    test('keeps query parameters of the destination', () {
      expect(
        redirect(signedOut, '/products?q=watch'),
        '/sign-in?from=%2Fproducts%3Fq%3Dwatch',
      );
    });
  });

  for (final session in [signedIn, const AdminPreviewSession()]) {
    group('when active (${session.runtimeType})', () {
      test('allows admin pages', () {
        expect(redirect(session, '/dashboard'), isNull);
        expect(redirect(session, '/products/new'), isNull);
      });

      test('leaves sign-in and loading for the remembered page', () {
        expect(redirect(session, '/sign-in?from=%2Fproducts'), '/products');
        expect(redirect(session, '/loading?from=%2Fproducts'), '/products');
      });

      test('defaults to the dashboard', () {
        expect(redirect(session, '/sign-in'), '/dashboard');
        expect(redirect(session, '/loading'), '/dashboard');
      });
    });
  }

  group('safeDestination', () {
    test('accepts pages of this app', () {
      expect(safeDestination('/products'), '/products');
      expect(safeDestination('/products/3/edit?x=1'), '/products/3/edit?x=1');
    });

    test('rejects other sites, so sign-in cannot be an open redirect', () {
      for (final raw in [
        'https://evil.example',
        '//evil.example/path',
        r'/\evil.example',
        'javascript:alert(1)',
        'products',
        '',
        null,
      ]) {
        expect(safeDestination(raw), isNull, reason: '$raw');
      }
    });

    test('rejects pages that are not destinations', () {
      expect(safeDestination('/'), isNull);
      expect(safeDestination('/sign-in'), isNull);
      expect(safeDestination('/loading?from=%2Fx'), isNull);
    });
  });
}
