import 'package:flutter/material.dart';
import 'package:qr_toll/features/auth/presentation/pages/otp_page.dart';
import 'package:qr_toll/features/auth/presentation/pages/sign_in_page.dart';
import 'package:qr_toll/features/auth/presentation/pages/sign_up_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/dashboard_page.dart';

class AppRoutes {
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const dashboard = '/dashboard';
  static const profile = '/profile';
  static const otpPage = '/otp-page';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case signIn:
        return MaterialPageRoute(builder: (_) => const SignInPage());

      case signUp:
        return MaterialPageRoute(builder: (_) => const SignUpPage());

      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardPage());
      case otpPage:
        final email = settings.arguments as String?;
        if (email == null) {
          throw Exception('Email is required for OTP page');
        }
        return MaterialPageRoute(builder: (_) => OtpPage(email: email));
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }
}
