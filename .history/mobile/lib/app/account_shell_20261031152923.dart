import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../widgets/in_app_notification_listener.dart';
import 'account_navigation_controller.dart';

/// Owns authenticated routes, notification banners,
/// and the persistent bottom navigation.
class AccountShell extends StatefulWidget {
  const AccountShell({
    super.key,
    required this.homeBuilder,
    required this.onNotificationSelected,
    this.notificationDestinationBuilder,
  });

  final WidgetBuilder homeBuilder;
  final ValueChanged<AppNotification> onNotificationSelected;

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
  final _routeObserver = _AccountRouteObserver();

  AccountNavigationController? _navigationController;
  bool _navigating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final user = context.read<AuthProvider>().currentUser;

    if (_navigationController == null && user != null) {
      _navigationController = AccountNavigationController(
        role: user.role,
      );
    }
  }

  @override
  void dispose() {
    _navigationController?.dispose();
    super.dispose();
  }

  Future<void> _goBack() async {
    if (_navigating) {
      return;
    }

    await _navigatorKey.currentState?.maybePop();
  }

  /// Respects pages that block leaving, including unfinished forms.
  Future<bool> _closeTopPage() async {
    final navigator = _navigatorKey.currentState;

    if (navigator == null || _routeObserver.isAtRoot) {
      return true;
    }

    final previousRoute = _routeObserver.currentRoute;

    await navigator.maybePop();

    if (!mounted) {
      return false;
    }

    await WidgetsBinding.instance.endOfFrame;

    if (!mounted) {
      return false;
    }

    return _routeObserver.currentRoute != previousRoute;
  }

  Future<bool> _returnToHomeRoute() async {
    while (!_routeObserver.isAtRoot) {
      final closed = await _closeTopPage();

      if (!mounted || !closed) {
        return false;
      }
    }

    return true;
  }

  Future<void> _selectTab(int index) async {
    if (_navigating) {
      return;
    }

    FocusScope.of(context).unfocus();
    _navigating = true;

    try {
      final returned = await _returnToHomeRoute();

      if (mounted && returned) {
        _navigationController?.selectTab(index);
      }
    } finally {
      _navigating = false;
    }
  }

  Future<void> _openPage(String routeName) async {
    if (_navigating) {
      return;
    }

    FocusScope.of(context).unfocus();
    _navigating = true;

    try {
      while (!_routeObserver.isAtRoot &&
          _routeObserver.currentRoute?.settings.name != routeName) {
        final closed = await _closeTopPage();

        if (!mounted || !closed) {
          return;
        }
      }

      if (!mounted ||
          _routeObserver.currentRoute?.settings.name == routeName) {
        return;
      }

      _navigatorKey.currentState?.pushNamed<void>(routeName);
    } finally {
      _navigating = false;
    }
  }

  /// Used by both notification cards and temporary banners.
  Future<void> _openNotification(
    AppNotification notification,
  ) async {
    if (_navigating) {
      return;
    }

    _navigating = true;

    try {
      final returned = await _returnToHomeRoute();

      if (!mounted || !returned) {
        return;
      }

      final destinationBuilder =
          widget.notificationDestinationBuilder?.call(notification);

      if (destinationBuilder == null) {
        widget.onNotificationSelected(notification);
        return;
      }

      _navigatorKey.currentState?.push<void>(
        MaterialPageRoute<void>(
          settings: RouteSettings(
            name: '/notification/${notification.id}',
          ),
          builder: destinationBuilder,
        ),
      );
    } finally {
      _navigating = false;
    }
  }

  Route<dynamic> _generateRoute(RouteSettings settings) {
    final WidgetBuilder builder;

    switch (settings.name) {
      case homeRoute:
        builder = widget.homeBuilder;
        break;

      case settingsRoute:
        builder = (_) => SettingsScreen(
              onBackPressed: () {
                _goBack();
              },
              onNotificationsPressed: () {
                _openPage(notificationsRoute);
              },
            );
        break;

      case notificationsRoute:
        builder = (_) => NotificationsScreen(
              onBackPressed: () {
                _goBack();
              },
              onSettingsPressed: () {
                _openPage(settingsRoute);
              },
              onNotificationSelected: (notification) {
                _openNotification(notification);
              },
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

  List<BottomNavigationBarItem> _navigationItems(UserRole role) {
    if (role == UserRole.fisherman) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt_outlined),
          activeIcon: Icon(Icons.list_alt),
          label: 'My Records',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_outline),
          activeIcon: Icon(Icons.people),
          label: 'Buyers',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ];
    }

    return const [
      BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'Home',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.receipt_long_outlined),
        activeIcon: Icon(Icons.receipt_long),
        label: 'My Orders',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        activeIcon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final controller = _navigationController;

    if (controller == null) {
      return const SizedBox.shrink();
    }

    return ChangeNotifierProvider<AccountNavigationController>.value(
      value: controller,
      child: InAppNotificationListener(
        onNotificationSelected: (notification) {
          _openNotification(notification);
        },
        child: Consumer<AccountNavigationController>(
          builder: (context, navigation, child) {
            final keyboardOpen =
                MediaQuery.viewInsetsOf(context).bottom > 0;

            return PopScope(
              canPop: navigation.isHomeSelected,
              onPopInvokedWithResult: (didPop, result) {
                if (!didPop &&
                    _routeObserver.isAtRoot &&
                    !navigation.isHomeSelected) {
                  navigation.selectHome();
                }
              },
              child: Scaffold(
                resizeToAvoidBottomInset: false,
                body: NavigatorPopHandler<Object?>(
                  onPopWithResult: (result) {
                    _goBack();
                  },
                  child: Navigator(
                    key: _navigatorKey,
                    observers: [_routeObserver],
                    initialRoute: homeRoute,
                    onGenerateRoute: _generateRoute,
                  ),
                ),
                bottomNavigationBar: keyboardOpen
                    ? null
                    : DecoratedBox(
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                        child: BottomNavigationBar(
                          currentIndex: navigation.selectedIndex,
                          onTap: (index) {
                            _selectTab(index);
                          },
                          type: BottomNavigationBarType.fixed,
                          backgroundColor: AppColors.background,
                          selectedItemColor: AppColors.primary,
                          unselectedItemColor: AppColors.textMuted,
                          selectedFontSize: 12,
                          unselectedFontSize: 12,
                          selectedLabelStyle: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                          showSelectedLabels: true,
                          showUnselectedLabels: true,
                          elevation: 0,
                          items: _navigationItems(navigation.role),
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Tracks routes without rebuilding during Navigator operations.
class _AccountRouteObserver extends NavigatorObserver {
  final List<Route<dynamic>> _routes = [];

  Route<dynamic>? get currentRoute {
    return _routes.isEmpty ? null : _routes.last;
  }

  bool get isAtRoot => _routes.length <= 1;

  @override
  void didPush(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    super.didPush(route, previousRoute);
    _routes.add(route);
  }

  @override
  void didPop(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    super.didPop(route, previousRoute);
    _routes.remove(route);
  }

  @override
  void didRemove(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    super.didRemove(route, previousRoute);
    _routes.remove(route);
  }

  @override
  void didReplace({
    Route<dynamic>? newRoute,
    Route<dynamic>? oldRoute,
  }) {
    super.didReplace(
      newRoute: newRoute,
      oldRoute: oldRoute,
    );

    final index = oldRoute == null ? -1 : _routes.indexOf(oldRoute);

    if (index != -1 && newRoute != null) {
      _routes[index] = newRoute;
    } else if (index != -1) {
      _routes.removeAt(index);
    }
  }
}