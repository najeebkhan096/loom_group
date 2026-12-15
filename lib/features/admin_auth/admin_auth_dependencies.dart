import 'package:get_it/get_it.dart';

import '../../core/config/app_config.dart';
import 'data/repositories/firebase_admin_auth_repository.dart';
import 'data/repositories/unconnected_admin_auth_repository.dart';
import 'domain/repositories/admin_auth_repository.dart';
import 'domain/usecases/sign_in_admin.dart';
import 'domain/usecases/sign_out_admin.dart';
import 'domain/usecases/watch_admin_user.dart';
import 'presentation/bloc/admin_session/admin_session_cubit.dart';
import 'presentation/bloc/sign_in/sign_in_cubit.dart';

/// Registers the admin authentication feature.
///
/// The repository follows [AppConfig.backend]: Firebase Auth, or, with the
/// bundled catalogue, a stand-in that nobody can sign in to (the admin then
/// offers its read-only preview instead).
void registerAdminAuthDependencies(GetIt getIt, {required AppConfig config}) {
  getIt
    ..registerLazySingleton<AdminAuthRepository>(
      () => switch (config.backend) {
        DataBackend.firebase => FirebaseAdminAuthRepository(
          auth: getIt(),
          firestore: getIt(),
        ),
        DataBackend.bundled => const UnconnectedAdminAuthRepository(),
      },
    )
    ..registerLazySingleton(() => WatchAdminUser(getIt()))
    ..registerLazySingleton(() => SignInAdmin(getIt()))
    ..registerLazySingleton(() => SignOutAdmin(getIt()))
    // One session for the app's lifetime, owned and closed by AdminApp.
    ..registerFactory(
      () => AdminSessionCubit(
        watchAdminUser: getIt(),
        signOutAdmin: getIt(),
        capabilities: getIt(),
      ),
    )
    ..registerFactory(() => SignInCubit(signInAdmin: getIt()));
}
