import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/errors/exceptions.dart';

/// Gets a Google ID token for Firebase, from the platform's account picker.
///
/// An interface so the repository can be tested without the plugin.
abstract interface class GoogleAccountSource {
  /// Shows the account picker. Gives `null` when the shopper closes it.
  /// Throws [DataLoadException] when Google sign-in can't run.
  Future<String?> pickIdToken();

  /// Forgets the chosen account, so the picker shows again next time.
  Future<void> signOut();
}

/// [GoogleAccountSource] backed by the google_sign_in plugin (Android and
/// iOS).
///
/// iOS needs its own client id, passed as [clientId]. Android needs the
/// project's web client id, passed as [serverClientId]: the plugin's fallback
/// looks the id up as a resource by name, which release builds strip.
class PluginGoogleAccountSource implements GoogleAccountSource {
  PluginGoogleAccountSource({
    GoogleSignIn? googleSignIn,
    this.clientId,
    this.serverClientId,
  }) : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final GoogleSignIn _googleSignIn;

  /// The OAuth client of this app (iOS).
  final String? clientId;

  /// The OAuth web client that Firebase Auth verifies ID tokens against.
  final String? serverClientId;

  /// The plugin must be initialized exactly once, before any other call.
  Future<void>? _initialization;

  Future<void> _ensureInitialized() => _initialization ??= _googleSignIn
      .initialize(clientId: clientId, serverClientId: serverClientId);

  @override
  Future<String?> pickIdToken() async {
    try {
      await _ensureInitialized();
      if (!_googleSignIn.supportsAuthenticate()) {
        throw const DataLoadException(
          'Google sign-in is not supported on this platform',
        );
      }
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const DataLoadException('Google returned no ID token');
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      return switch (error.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted => null,
        _ => throw DataLoadException(
          'Google sign-in failed: ${error.code.name}',
          error,
        ),
      };
    }
  }

  @override
  Future<void> signOut() async {
    if (_initialization == null) return;
    await _ensureInitialized();
    await _googleSignIn.signOut();
  }
}
