import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Core
import 'package:qr_toll/core/constants/auth_constants.dart';
import 'package:qr_toll/core/network/network_info.dart';

// Auth Feature Imports
import 'package:qr_toll/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:qr_toll/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:qr_toll/features/auth/domain/repositories/auth_repository.dart';
import 'package:qr_toll/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:qr_toll/features/auth/domain/usecases/signin_usecase.dart';
import 'package:qr_toll/features/auth/domain/usecases/signin_with_google_usecase.dart';
import 'package:qr_toll/features/auth/domain/usecases/signout_usecase.dart';
import 'package:qr_toll/features/auth/domain/usecases/signup_usecase.dart';
import 'package:qr_toll/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:qr_toll/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // 1. Initialize External (Supabase)
  final supabase = await Supabase.initialize(
    url: AuthConstants.supabaseUrl,
    anonKey: AuthConstants.supabaseAnonKey,
  );

  sl.registerLazySingleton(() => supabase.client);

  // Core Network Info
  sl.registerLazySingleton(() => InternetConnectionChecker.instance);
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerSingletonAsync<SharedPreferences>(() async {
    return await SharedPreferences.getInstance();
  });
  void initAuth() {
    // Datasource
    sl.registerLazySingleton<AuthRemoteDatasource>(
      () => AuthRemoteDatasourceImpl(supabaseClient: sl()),
    );

    // Repository
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDatasource: sl(), networkInfo: sl()),
    );

    // Usecases
    sl.registerLazySingleton(() => SigninUsecase(repository: sl()));
    sl.registerLazySingleton(() => SignupUsecase(repository: sl()));
    sl.registerLazySingleton(() => SignoutUsecase(repository: sl()));
    sl.registerLazySingleton(() => SigninWithGoogleUsecase(repository: sl()));
    sl.registerLazySingleton(() => GetCurrentUserUsecase(repository: sl()));
    sl.registerLazySingleton(() => VerifyOtpUsecase(repository: sl()));

    // Bloc
    sl.registerFactory(
      () => AuthBloc(
        signinUsecase: sl(),
        signupUsecase: sl(),
        signoutUsecase: sl(),
        signinWithGoogleUsecase: sl(),
        verifyOtpUsecase: sl(),
        getCurrentUserUsecase: sl(),
      ),
    );
  }

  initAuth();
}
