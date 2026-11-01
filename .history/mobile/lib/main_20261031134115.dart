import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/account_shell.dart';
import 'app/auth_gate.dart';
import 'models/app_notification.dart';
import 'providers/auth_provider.dart';
import 'providers/buyer_requests_provider.dart';
import 'providers/catches_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/buyers/buyers_home_screen.dart';
import 'screens/home/main_navigation_screen.dart';
import 'screens/home/session_home_screen.dart';
import 'screens/records/catch_form_screen.dart';
import 'screens/records/records_home_screen.dart';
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
        ChangeNotifierProvider(
          create: (_) => CatchesProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => BuyerRequestsProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  void _showNotificationSummary(
    BuildContext context,
    AppNotification notification,
  ) {
    // Replaced with related-content navigation as features are connected.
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
  }

  Widget _buildFishermanShell(BuildContext context) {
    return AccountShell(
      onNotificationSelected: (notification) {
        _showNotificationSummary(context, notification);
      },
      homeBuilder: (homeContext) {
        return MainNavigationScreen(
          recordsBuilder: (_) => const RecordsHomeScreen(),
          buyersBuilder: (_) => const BuyersHomeScreen(),
          onEdit: (listing) {
            // Use the context inside AccountShell's Navigator.
            Navigator.of(homeContext).push<bool>(
              MaterialPageRoute<bool>(
                builder: (_) => CatchFormScreen(
                  listingId: listing.id,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBuyerShell(BuildContext context) {
    // The buyer's dedicated navigation will be built separately.
    return AccountShell(
      homeBuilder: (_) => const SessionHomeScreen(),
      onNotificationSelected: (notification) {
        _showNotificationSummary(context, notification);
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
        fishermanBuilder: _buildFishermanShell,
        buyerBuilder: _buildBuyerShell,
      ),
    );
  }
}