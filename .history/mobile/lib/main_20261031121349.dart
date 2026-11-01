import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/account_shell.dart';
import 'app/auth_gate.dart';
import 'providers/auth_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home/session_home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationsProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Widget _buildAccountShell(BuildContext context) {
    return AccountShell(
      homeBuilder: (_) => const SessionHomeScreen(),
      onNotificationSelected: (notification) {
        // Temporary alert summary.
        // Feature screens will replace this with destination navigation.
        showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: Text(notification.title),
              content: SingleChildScrollView(
                child: Text(notification.message),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FishCon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: AuthGate(
        fishermanBuilder: _buildAccountShell,
        buyerBuilder: _buildAccountShell,
      ),
    );
  }
}