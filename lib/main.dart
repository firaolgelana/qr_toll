import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; 
import 'package:qr_toll/core/routes/app_routes.dart';

// 🔥 IMPORT YOUR THEME CONFIG & THEME BLOC HERE 🔥
import 'package:qr_toll/core/theme/app_theme.dart'; 
import 'package:qr_toll/features/settings/presentation/bloc/theme_bloc.dart';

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
      providers:[
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(GetCurrentUserEvent()),
        ),
        // 🔥 ADD THE THEME BLOC HERE (and load saved theme on startup) 🔥
        BlocProvider(
          create: (_) => sl<ThemeBloc>()..add(LoadThemeEvent()),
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
    // 🔥 WRAP MATERIAL APP WITH BLOC BUILDER 🔥
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          
          // 🔥 APPLY THE THEMES HERE 🔥
          theme: AppTheme.lightTheme,        // Your Light Theme config
          darkTheme: AppTheme.darkTheme,     // Your Dark Theme config
          themeMode: state.themeMode,        // Listens to the BLoC State
          
          initialRoute: AppRoutes.signIn, 
          onGenerateRoute: AppRoutes.generateRoute,
        );
      },
    );
  }
}