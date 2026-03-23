import 'package:flutter/material.dart';
import 'package:qr_toll/features/auth/presentation/widgets/email_sign_up.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

// 1. Add SingleTickerProviderStateMixin for the TabController
class _SignUpPageState extends State<SignUpPage> {
  @override
  Widget build(BuildContext context) {
    const Color darkBg = Color(0xFF1D2733);

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: darkBg,
        elevation: 0,
        title: const Center(
          child: Text('Create Account', style: TextStyle(color: Colors.white)),
        ),
      ),
      // 4. Show the EmailSignUp page directly
      body: const EmailSignUp(),
    );
  }
}
