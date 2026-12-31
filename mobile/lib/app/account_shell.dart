import 'workspace_sidebar.dart';
import '../screens/messages/conversations_screen.dart';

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
    this.useNavigationRail = false,
    this.shortcuts = const {},
    required this.homeBuilder,
    required this.onNotificationSelected,
    this.notificationDestinationBuilder,
  });

  final bool useNavigationRail;
  final Map<String, WidgetBuilder> shortcuts;
  final WidgetBuilder homeBuilder;
  final ValueChanged<AppNotification> onNotificationSelected;

  final WidgetBuilder? Function(AppNotification notification)?
  notificationDestinationBuilder;

  static void selectTab(BuildContext context, int index) =>
      _stateOf(context)._selectTab(index);

  /// Let sidebar changes await the same discard decision as Back.
  static void registerFormGuard(
    BuildContext context,
    Future<bool> Function() confirm,
  ) {
    final route = ModalRoute.of(context);
    final shell = context.findAncestorStateOfType<_AccountShellState>();
    if (shell != null && route != null) shell._formGuards[route] = confirm;
  }

  static void openSettings(BuildContext context) {
    _stateOf(context)._openPage(_AccountShellState.settingsRoute);
  }

  static void openNotifications(BuildContext context) {
    _stateOf(context)._openPage(_AccountShellState.notificationsRoute);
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
  bool _collapsed = false;
  String? _route = '/';
  late final _routeObserver = _AccountRouteObserver((name) {
    if (mounted && name != _route) setState(() => _route = name);
  });

  AccountNavigationController? _navigationController;
  bool _navigating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final user = context.read<AuthProvider>().currentUser;

    if (_navigationController == null && user != null) {
      _navigationController = AccountNavigationController(role: user.role);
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
  final _formGuards = Expando<Future<bool> Function()>();

  Future<bool> _closeTopPage() async {
    final navigator = _navigatorKey.currentState;

    if (navigator == null || _routeObserver.isAtRoot) {
      return true;
    }

    final previousRoute = _routeObserver.currentRoute;

    // Sidebar shortcuts must swap routes before the next paint. Leave
    // protected forms and dialogs to their own dismissal handlers.
    if (widget.useNavigationRail &&
        MediaQuery.sizeOf(context).width >= 900 &&
        previousRoute is PageRoute &&
        !previousRoute.willHandlePopInternally) {
      if (previousRoute.popDisposition != RoutePopDisposition.pop) {
        final confirm = _formGuards[previousRoute];
        if (confirm == null ||
            !await confirm() ||
            !mounted ||
            previousRoute != _routeObserver.currentRoute) {
          return false;
        }
      }
      navigator.removeRoute(previousRoute);
      return true;
    }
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

      if (!mounted || _routeObserver.currentRoute?.settings.name == routeName) {
        return;
      }

      _navigatorKey.currentState?.pushNamed<dynamic>(routeName);
    } finally {
      _navigating = false;
    }
  }

  /// Used by both notification cards and temporary banners.
  Future<void> _openNotification(AppNotification notification) async {
    if (_navigating) {
      return;
    }

    _navigating = true;

    try {
      final returned = await _returnToHomeRoute();

      if (!mounted || !returned) {
        return;
      }

      final destinationBuilder = widget.notificationDestinationBuilder?.call(
        notification,
      );

      if (destinationBuilder == null) {
        widget.onNotificationSelected(notification);
        return;
      }

      _navigatorKey.currentState?.push<void>(
        MaterialPageRoute<void>(
          settings: RouteSettings(name: '/notification/${notification.id}'),
          builder: destinationBuilder,
        ),
      );
    } finally {
      _navigating = false;
    }
  }

  Route<dynamic> _generateRoute(RouteSettings settings) {
    final WidgetBuilder builder;

    final shortcut = widget.shortcuts[settings.name];
    if (shortcut != null) {
      return MaterialPageRoute<dynamic>(settings: settings, builder: shortcut);
    }
    switch (settings.name) {
      case '/messages':
        builder = (_) => const ConversationsScreen();
        break;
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
        throw FlutterError('Unknown account route: ${settings.name}');
    }

    return MaterialPageRoute<void>(settings: settings, builder: builder);
  }

  List<NavigationDestination> _navigationItems(UserRole role) {
    if (role == UserRole.fisherman) {
      return const [
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.list_alt_outlined),
          selectedIcon: Icon(Icons.list_alt),
          label: 'My Records',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: 'Buyers',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ];
    }

    return const [
      NavigationDestination(
        icon: Icon(Icons.storefront_outlined),
        selectedIcon: Icon(Icons.storefront),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'My Orders',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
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
            final c = context.fishColors;
            final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

            final wide =
                widget.useNavigationRail &&
                MediaQuery.sizeOf(context).width >= 900;
            final content = NavigatorPopHandler<Object?>(
              onPopWithResult: (result) {
                _goBack();
              },
              child: Navigator(
                key: _navigatorKey,
                observers: [_routeObserver],
                initialRoute: homeRoute,
                onGenerateRoute: _generateRoute,
              ),
            );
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
                body: wide
                    ? Row(
                        children: [
                          WorkspaceSidebar(
                            collapsed: _collapsed,
                            toggle: () =>
                                setState(() => _collapsed = !_collapsed),
                            index: navigation.selectedIndex,
                            select: _selectTab,
                            open: _openPage,
                            route: _route,
                          ),
                          Expanded(
                            child: DecoratedBox(
                              decoration: WorkspaceAppearance.background(
                                Theme.of(context).brightness ==
                                    Brightness.light,
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                  scaffoldBackgroundColor: Colors.transparent,
                                  pageTransitionsTheme: PageTransitionsTheme(
                                    builders: {
                                      for (final platform
                                          in TargetPlatform.values)
                                        platform: const _WorkspaceTransition(),
                                    },
                                  ),
                                ),
                                child: content,
                              ),
                            ),
                          ),
                        ],
                      )
                    : DecoratedBox(
                        decoration: WorkspaceAppearance.background(c.light),
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            scaffoldBackgroundColor: Colors.transparent,
                          ),
                          child: content,
                        ),
                      ),
                bottomNavigationBar: wide || keyboardOpen
                    ? null
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: c.divider)),
                          color: c.light
                              ? Colors.white
                              : const Color(0xff071a2a),
                        ),
                        child: NavigationBarTheme(
                          data: NavigationBarThemeData(
                            labelTextStyle: WidgetStateProperty.resolveWith((
                              states,
                            ) {
                              final active = states.contains(
                                WidgetState.selected,
                              );
                              return TextStyle(
                                fontSize: 12,
                                color: active ? c.primary : c.textSecondary,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              );
                            }),
                            iconTheme: WidgetStateProperty.resolveWith(
                              (states) => IconThemeData(
                                size: 22,
                                color: states.contains(WidgetState.selected)
                                    ? c.onPrimary
                                    : c.textSecondary,
                              ),
                            ),
                          ),
                          child: NavigationBar(
                            height: 68,
                            backgroundColor: Colors.transparent,
                            surfaceTintColor: Colors.transparent,
                            elevation: 0,
                            indicatorColor: c.primary,
                            selectedIndex: navigation.selectedIndex,
                            onDestinationSelected: _selectTab,
                            destinations: _navigationItems(navigation.role),
                          ),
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
  _AccountRouteObserver(this.changed);
  final ValueChanged<String?> changed;
  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (currentRoute == topRoute) changed(topRoute.settings.name);
    });
  }

  final List<Route<dynamic>> _routes = [];

  Route<dynamic>? get currentRoute {
    return _routes.isEmpty ? null : _routes.last;
  }

  bool get isAtRoot => _routes.length <= 1;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _routes.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _routes.remove(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _routes.remove(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);

    final index = oldRoute == null ? -1 : _routes.indexOf(oldRoute);

    if (index != -1 && newRoute != null) {
      _routes[index] = newRoute;
    } else if (index != -1) {
      _routes.removeAt(index);
    }
  }
}

class _WorkspaceTransition extends PageTransitionsBuilder {
  const _WorkspaceTransition();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return DecoratedBox(
      decoration: WorkspaceAppearance.background(
        Theme.of(context).brightness == Brightness.light,
      ),
      child: FadeTransition(
        opacity: animation.drive(
          CurveTween(curve: const Interval(0, .65, curve: Curves.easeOutCubic)),
        ),
        child: child,
      ),
    );
  }
}
