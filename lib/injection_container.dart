import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:qr_toll/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:qr_toll/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:qr_toll/features/profile/domain/repositories/profile_repository.dart';
import 'package:qr_toll/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:qr_toll/features/profile/domain/usecases/set_credentials_usecase.dart';
import 'package:qr_toll/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:qr_toll/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:qr_toll/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:qr_toll/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:qr_toll/features/settings/domain/repositories/settings_repository.dart';
import 'package:qr_toll/features/settings/domain/usecases/change_password_usecase.dart';
import 'package:qr_toll/features/settings/domain/usecases/change_username_usecase.dart';
import 'package:qr_toll/features/settings/domain/usecases/delete_account_usecase.dart';
import 'package:qr_toll/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:qr_toll/features/settings/domain/usecases/logout_usecase.dart';
import 'package:qr_toll/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:qr_toll/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:qr_toll/features/toll/data/datasources/location_local_data_source.dart';
import 'package:qr_toll/features/toll/data/datasources/toll_remote_data_source.dart';
import 'package:qr_toll/features/toll/data/repositories/toll_repository_impl.dart';
import 'package:qr_toll/features/toll/domain/repositories/toll_repository.dart';
import 'package:qr_toll/features/toll/domain/usecases/process_toll_scan_usecase.dart';
import 'package:qr_toll/features/toll/presentation/bloc/toll_bloc.dart';
import 'package:qr_toll/features/trips/data/datasources/trip_remote_datasource.dart';
import 'package:qr_toll/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:qr_toll/features/trips/domain/repositories/trip_repository.dart';
import 'package:qr_toll/features/trips/domain/usecases/get_active_trip_usecase.dart';
import 'package:qr_toll/features/trips/domain/usecases/get_trip_history_usecase.dart';
import 'package:qr_toll/features/trips/presentation/bloc/trip_bloc.dart';
import 'package:qr_toll/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:qr_toll/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:qr_toll/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:qr_toll/features/wallet/domain/usecases/get_transactions_usecase.dart';
import 'package:qr_toll/features/wallet/domain/usecases/get_wallet_usecase.dart';
import 'package:qr_toll/features/wallet/domain/usecases/top_up_wallet_usecase.dart';
import 'package:qr_toll/features/wallet/domain/usecases/transfer_money_usecase.dart';
import 'package:qr_toll/features/wallet/domain/usecases/verify_recipient_usecase.dart';
import 'package:qr_toll/features/wallet/presentation/bloc/wallet_bloc.dart';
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

  void initProfile() {
    // 1. Remote Data Source
    sl.registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(sl()),
    );

    // 2. Repository Implementation
    sl.registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(remoteDataSource: sl()),
    );

    // 3. Use Cases
    sl.registerLazySingleton(() => GetProfileUsecase(repository: sl()));

    // Note: Using named parameter 'repository' as per your UpdateProfileUsecase example
    sl.registerLazySingleton(() => UpdateProfileUsecase(repository: sl()));

    sl.registerLazySingleton(() => SetCredentialsUseCase(repository: sl()));

    // 4. Bloc
    sl.registerFactory(
      () => ProfileBloc(
        getProfileUseCase: sl(),
        updateProfileUseCase: sl(),
        setCredentialsUseCase: sl(),
      ),
    );
  }

  void initWallet() {
    sl.registerLazySingleton<WalletRemoteDataSource>(
      () => WalletRemoteDataSourceImpl(sl()),
    );
    sl.registerLazySingleton<WalletRepository>(
      () => WalletRepositoryImpl(remoteDataSource: sl()),
    );
    // Wallet Use Cases
    sl.registerLazySingleton(() => GetWalletUseCase(sl()));
    sl.registerLazySingleton(() => GetTransactionsUseCase(sl()));
    sl.registerLazySingleton(() => TopUpWalletUseCase(sl()));
    sl.registerLazySingleton(() => VerifyRecipientUseCase(sl()));
    sl.registerLazySingleton(() => TransferMoneyUseCase(sl()));

    sl.registerFactory(
      () => WalletBloc(
        getWalletUseCase: sl(),
        getTransactionsUseCase: sl(),
        topUpWalletUseCase: sl(),
        verifyRecipientsUseCase: sl(),
        transferMoneyUseCase: sl(),
      ),
    );
  }

  void initTrips() {
    // Datasource
    sl.registerLazySingleton<TripRemoteDataSource>(
      () => TripRemoteDataSourceImpl(sl()),
    );

    // Repository
    sl.registerLazySingleton<TripRepository>(
      () => TripRepositoryImpl(remoteDataSource: sl()),
    );

    // Use Cases
    sl.registerLazySingleton(() => GetTripHistoryUseCase(sl()));
    sl.registerLazySingleton(() => GetActiveTripUseCase(sl()));

    // Bloc
    sl.registerFactory(
      () => TripBloc(getTripHistoryUseCase: sl(), getActiveTripUseCase: sl()),
    );
  }

  void initToll() {
    sl.registerLazySingleton<LocationLocalDataSource>(
      () => LocationLocalDataSourceImpl(),
    );

    sl.registerLazySingleton<TollRemoteDataSource>(
      () => TollRemoteDataSourceImpl(
        supabaseClient:
            sl(), // Requires SupabaseClient to be registered globally
      ),
    );
    sl.registerLazySingleton<TollRepository>(
      () => TollRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource:
            sl(), // Added the local data source for location verification
      ),
    );
    sl.registerLazySingleton(() => ProcessTollScanUseCase(sl()));

    sl.registerFactory(() => TollBloc(processTollScanUseCase: sl()));
  }

  void initSettings() {
    sl.registerLazySingleton<SettingsRemoteDataSource>(
      () => SettingsRemoteDataSourceImpl(sl()),
    );
    sl.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(remoteDataSource: sl()),
    );

    sl.registerLazySingleton(() => GetSettingsUsecase(repository: sl()));
    sl.registerLazySingleton(() => UpdatePasswordUseCase(sl()));
    sl.registerLazySingleton(() => ChangeUsernameUsecase(repository: sl()));
    sl.registerLazySingleton(() => LogoutUsecase(repository: sl()));
    sl.registerLazySingleton(() => DeleteAccountUsecase(repository: sl()));

    sl.registerFactory(
      () => SettingsBloc(
        getSettingsUseCase: sl(),
        updatePasswordUseCase: sl(),
        updateUsernameUseCase: sl(),
        logoutUseCase: sl(),
        deleteAccountUseCase: sl(),
      ),
    );
  }

  initTheme() {
    sl.registerFactory<ThemeBloc>(() => ThemeBloc(prefs: sl()));
  }

  initAuth();
  initProfile();
  initWallet();
  initTrips();
  initToll();
  initSettings();
  initTheme();
}
