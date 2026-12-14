import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../../core/config/app_config.dart';
import '../../firebase_options.dart';
import 'data/datasources/google_account_source.dart';
import 'data/repositories/firebase_customer_auth_repository.dart';
import 'data/repositories/unconnected_customer_auth_repository.dart';
import 'domain/repositories/customer_auth_repository.dart';
import 'domain/usecases/account_use_cases.dart';
import 'presentation/bloc/account_form/account_form_cubit.dart';
import 'presentation/bloc/account_session/account_session_cubit.dart';

/// Registers shopper accounts.
///
/// The repository follows [AppConfig.backend]: Firebase Auth with email and
/// Google, or, with the bundled catalogue, a stand-in without accounts.
void registerAccountDependencies(GetIt getIt, {required AppConfig config}) {
  getIt
    ..registerLazySingleton<CustomerAuthRepository>(
      () => switch (config.backend) {
        DataBackend.firebase => FirebaseCustomerAuthRepository(
          auth: getIt(),
          google: PluginGoogleAccountSource(
            // Android reads its client id from google-services.json.
            clientId: defaultTargetPlatform == TargetPlatform.iOS
                ? DefaultFirebaseOptions.ios.iosClientId
                : null,
          ),
        ),
        DataBackend.bundled => const UnconnectedCustomerAuthRepository(),
      },
    )
    ..registerLazySingleton(() => WatchCustomer(getIt()))
    ..registerLazySingleton(() => SignInCustomer(getIt()))
    ..registerLazySingleton(() => RegisterCustomer(getIt()))
    ..registerLazySingleton(() => SignInWithGoogle(getIt()))
    ..registerLazySingleton(() => SendPasswordReset(getIt()))
    ..registerLazySingleton(() => SignOutCustomer(getIt()))
    // One session for the app's lifetime, owned and closed by LoomApp.
    ..registerFactory(
      () =>
          AccountSessionCubit(watchCustomer: getIt(), signOutCustomer: getIt()),
    )
    ..registerFactory(
      () => AccountFormCubit(
        signInCustomer: getIt(),
        registerCustomer: getIt(),
        signInWithGoogle: getIt(),
        sendPasswordReset: getIt(),
      ),
    );
}
