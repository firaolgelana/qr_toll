import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; 
import 'package:qr_toll/core/routes/app_routes.dart';
import 'package:qr_toll/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:qr_toll/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:qr_toll/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:qr_toll/features/toll/presentation/bloc/toll_bloc.dart';
import 'package:qr_toll/features/trips/presentation/bloc/trip_bloc.dart';
import 'package:qr_toll/features/wallet/presentation/bloc/wallet_bloc.dart'; 
import 'package:qr_toll/injection_container.dart'; 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(GetCurrentUserEvent()),
        ),
        BlocProvider<ProfileBloc>(create: (context) => sl<ProfileBloc>()),
        BlocProvider<WalletBloc>(create: (context) => sl<WalletBloc>()),
        BlocProvider<TripBloc>(create: (context) => sl<TripBloc>()),
        BlocProvider<TollBloc>(create: (context) => sl<TollBloc>()),
        BlocProvider<SettingsBloc>(create: (context) => sl<SettingsBloc>()),

      ],
      child: const MyApp(),
    ),
  );
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.signIn, 
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}