import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/settings/settings_screen.dart';

/// Keeps authenticated navigation inside the current account.
///
/// The home screen remains underneath Settings and Notifications,
/// preserving its state when either page is opened.
class AccountShell extends StatefulWidget {
  const AccountShell({
    super.key,
    required this.homeBuilder,
    required this.onNotificationSelected,
  });

  final WidgetBuilder homeBuilder;
  final ValueChanged<AppNotification> onNotificationSelected;

  /// Opens Settings from any screen inside this shell.
  static void openSettings(BuildContext context) {
    _stateOf(context)._openPage(_AccountShellState.settingsRoute);
  }

  /// Opens Notifications from any screen inside this shell.
  static void openNotifications(BuildContext context) {
    _stateOf(context)._openPage(
      _AccountShellState.notificationsRoute,
    );
  }

  static _AccountShellState _stateOf(BuildContext context) {
    final state = context.findAncestorStateOfType<_AccountShellState>();

    if (state == null) {
      throw FlutterError(
        'AccountShell navigation requires a context inside AccountShell.',
      );
    }

    return state;
  }

  @override
  State<AccountShell> createState() => _AccountShellState();
}

class _AccountShellState extends State<AccountShell> {
  static const String homeRoute = '/';
  static const String settingsRoute = '/settings';
  static const String notificationsRoute = '/notifications';

  final _navigatorKey = GlobalKey<NavigatorState>();

  void _openPage(String routeName) {
    final navigator = _navigatorKey.currentState;

    if (navigator == null) {
      return;
    }

    bool destinationExists = false;

    // Return to an existing destination, or to Home before opening it.
    // This avoids accumulating copies of the utility pages.
    navigator.popUntil((route) {
      if (route.settings.name == routeName) {
        destinationExists = true;
        return true;
      }

      return route.isFirst;
    });

    if (!destinationExists) {
      navigator.pushNamed<void>(routeName);
    }
  }

  void _goBack() {
    _navigatorKey.currentState?.maybePop();
  }

  void _openNotification(AppNotification notification) {
    // Return to the account's main interface before opening its content.
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);

    widget.onNotificationSelected(notification);
  }

  Route<dynamic> _generateRoute(RouteSettings settings) {
    final WidgetBuilder builder;

    switch (settings.name) {
      case homeRoute:
        builder = widget.homeBuilder;
        break;

      case settingsRoute:
        builder = (_) => SettingsScreen(
              onBackPressed: _goBack,
              onNotificationsPressed: () {
                _openPage(notificationsRoute);
              },
            );
        break;

      case notificationsRoute:
        builder = (_) => NotificationsScreen(
              onBackPressed: _goBack,
              onSettingsPressed: () {
                _openPage(settingsRoute);
              },
              onNotificationSelected: _openNotification,
            );
        break;

      default:
        throw FlutterError(
          'Unknown account route: ${settings.name}',
        );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler<Object?>(
      onPopWithResult: (result) {
        _navigatorKey.currentState?.pop(result);
      },
      child: Navigator(
        key: _navigatorKey,
        initialRoute: homeRoute,
        onGenerateRoute: _generateRoute,
      ),
    );
  }
}