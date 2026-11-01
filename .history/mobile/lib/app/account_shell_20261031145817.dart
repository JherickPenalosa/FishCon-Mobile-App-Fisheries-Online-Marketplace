import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/settings/settings_screen.dart';

/// Keeps authenticated navigation inside the current account.
class AccountShell extends StatefulWidget {
  const AccountShell({
    super.key,
    required this.homeBuilder,
    required this.onNotificationSelected,
    this.notificationDestinationBuilder,
  });

  final WidgetBuilder homeBuilder;

  /// Fallback when a notification has no connected destination.
  final ValueChanged<AppNotification> onNotificationSelected;

  /// Returns the page builder for a notification.
  ///
  /// Return null to use onNotificationSelected instead.
  final WidgetBuilder? Function(AppNotification notification)?
      notificationDestinationBuilder;

  static void openSettings(BuildContext context) {
    _stateOf(context)._openPage(
      _AccountShellState.settingsRoute,
    );
  }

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

    // Reuse an existing utility page rather than adding another copy.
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
    final navigator = _navigatorKey.currentState;

    if (navigator == null) {
      return;
    }

    final destinationBuilder =
        widget.notificationDestinationBuilder?.call(notification);

    // Keep the account's main interface beneath the destination.
    navigator.popUntil((route) => route.isFirst);

    if (destinationBuilder == null) {
      widget.onNotificationSelected(notification);
      return;
    }

    // Push inside this account's Navigator, preserving access
    // to the shared header navigation and account providers.
    navigator.push<void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(
          name: '/notification/${notification.id}',
        ),
        builder: destinationBuilder,
      ),
    );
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