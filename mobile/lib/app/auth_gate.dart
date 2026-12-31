import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/auth_screen.dart';

/// Displays authentication screens or the logged-in user's destination.
///
/// Destination builders let us connect each role's screens separately.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    this.signedOutBuilder,
    required this.fishermanBuilder,
    required this.buyerBuilder,
  });

  final WidgetBuilder? signedOutBuilder;
  final WidgetBuilder fishermanBuilder;
  final WidgetBuilder buyerBuilder;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return signedOutBuilder?.call(context) ??
          const AuthScreen(key: ValueKey('authentication'));
    }

    final destinationBuilder = switch (user.role) {
      UserRole.fisherman => fishermanBuilder,
      UserRole.buyer => buyerBuilder,
    };

    return KeyedSubtree(
      // A different account receives its own screen state.
      key: ValueKey('account_${user.id}'),
      child: Builder(builder: destinationBuilder),
    );
  }
}
