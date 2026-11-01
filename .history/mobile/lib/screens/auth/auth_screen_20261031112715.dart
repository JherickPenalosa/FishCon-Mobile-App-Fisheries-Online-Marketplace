import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'register_screen.dart';

/// Switches between Login and Register before authentication.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _showRegister = false;

  void _openRegister() {
    FocusScope.of(context).unfocus();

    setState(() {
      _showRegister = true;
    });
  }

  void _openLogin() {
    FocusScope.of(context).unfocus();

    setState(() {
      _showRegister = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // On Register, the device's Back action returns to Login.
      canPop: !_showRegister,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _showRegister) {
          _openLogin();
        }
      },
      child: _showRegister
          ? RegisterScreen(
              onLogin: _openLogin,
            )
          : LoginScreen(
              onCreateAccount: _openRegister,
            ),
    );
  }
}