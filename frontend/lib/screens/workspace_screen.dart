import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../providers/notifications_provider.dart';
import '../widgets/fishcon_brand.dart';

/// Destinations shared by the desktop sidebar and compact-screen drawer.
enum WorkspaceSection {
  marketplace,
  myRecords,
  reservations,
  messages,
  notifications,
  profile,
  settings,
}

/// The authenticated workspace. The app continues to own [authProvider].
///
/// Feature screens can be supplied through [pageBuilders] as they are added.
/// Use an account-ID key when connecting this screen at the app root.
class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({
    super.key,
    required this.authProvider,
    required this.onLoggedOut,
    this.pageBuilders = const {},
    this.notificationsProvider,
  });

  final AuthProvider authProvider;
  final VoidCallback onLoggedOut;
  final Map<WorkspaceSection, WidgetBuilder> pageBuilders;

  /// Owned by the application root. Optional until notification integration.
  final NotificationsProvider? notificationsProvider;

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  WorkspaceSection _selectedSection = WorkspaceSection.marketplace;

  bool get _notificationsEnabled =>
      widget.notificationsProvider != null &&
      widget.pageBuilders.containsKey(WorkspaceSection.notifications);

  // Show Settings only after the root supplies its feature screen.
  bool get _settingsEnabled =>
      widget.pageBuilders.containsKey(WorkspaceSection.settings);

  List<WorkspaceSection> _sectionsFor(AppUser user) {
    return [
      WorkspaceSection.marketplace,
      if (user.isFisherman) WorkspaceSection.myRecords,
      WorkspaceSection.reservations,
      WorkspaceSection.messages,
      if (_notificationsEnabled) WorkspaceSection.notifications,
      WorkspaceSection.profile,
      if (_settingsEnabled) WorkspaceSection.settings,
    ];
  }

  String _label(WorkspaceSection section, AppUser user) {
    return switch (section) {
      WorkspaceSection.marketplace => 'Marketplace',
      WorkspaceSection.myRecords => 'My Records',
      WorkspaceSection.reservations =>
        user.isFisherman ? 'Order Requests' : 'My Orders',
      WorkspaceSection.messages => 'Messages',
      WorkspaceSection.notifications => 'Notifications',
      WorkspaceSection.profile => 'My Profile',
      WorkspaceSection.settings => 'Settings',
    };
  }

  void _selectSection(WorkspaceSection section) {
    _scaffoldKey.currentState?.closeDrawer();
    if (_selectedSection == section) return;
    setState(() => _selectedSection = section);
  }

  void _logout() {
    _scaffoldKey.currentState?.closeDrawer();
    widget.authProvider.logout();
    widget.onLoggedOut();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.authProvider,
      builder: (context, child) {
        final user = widget.authProvider.currentUser;
        if (user == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: _WorkspaceContent(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FishConBrand(),
                    const SizedBox(height: 32),
                    const Text(
                      'Log in to continue.',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: widget.onLoggedOut,
                      child: const Text('Back to FishCon'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final sections = _sectionsFor(user);
        final selected = sections.contains(_selectedSection)
            ? _selectedSection
            : WorkspaceSection.marketplace;

        return LayoutBuilder(
          builder: (context, constraints) {
            final textScale =
                MediaQuery.textScalerOf(context).scale(16) / 16;
            final showSidebar = constraints.maxWidth >= 1100 * textScale;
            final drawerWidth =
                (constraints.maxWidth * 0.9).clamp(0.0, 320.0).toDouble();

            return Scaffold(
              key: _scaffoldKey,
              backgroundColor: AppColors.background,
              drawer: showSidebar
                  ? null
                  : Drawer(
                      width: drawerWidth,
                      backgroundColor: AppColors.navbarBackground,
                      child: SafeArea(child: _navigation(user, selected)),
                    ),
              body: SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showSidebar)
                      Container(
                        width: 260,
                        decoration: const BoxDecoration(
                          color: AppColors.navbarBackground,
                          border: Border(
                            right: BorderSide(color: AppColors.divider),
                          ),
                        ),
                        child: _navigation(user, selected),
                      ),
                    Expanded(
                      child: Column(
                        children: [
                          _header(user, selected, showMenu: !showSidebar),
                          const Divider(
                            height: 1,
                            color: AppColors.divider,
                          ),
                          Expanded(
                            child: KeyedSubtree(
                              key: ValueKey('${user.id}-${selected.name}'),
                              child: _page(user, selected),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _navigation(AppUser user, WorkspaceSection selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: FishConBrand(
                    fontSize: 24,
                    onTap: () =>
                        _selectSection(WorkspaceSection.marketplace),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${user.role.label} workspace',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                for (final section in _sectionsFor(user))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Semantics(
                      selected: selected == section,
                      child: TextButton(
                        onPressed: () => _selectSection(section),
                        style: TextButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          foregroundColor: selected == section
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          backgroundColor: selected == section
                              ? AppColors.selectedBackground
                              : Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _label(section, user),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                user.fullName,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _logout,
                child: const Text('Log Out'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _header(
    AppUser user,
    WorkspaceSection selected, {
    required bool showMenu,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        children: [
          if (showMenu) ...[
            IconButton(
              tooltip: 'Open navigation',
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              color: AppColors.primary,
              icon: const Icon(Icons.menu_rounded),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    _label(selected, user),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  user.location,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (_notificationsEnabled) ...[
            const SizedBox(width: 8),
            _notificationBell(selected),
          ],
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'Open my profile',
            onPressed: () => _selectSection(WorkspaceSection.profile),
            icon: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.selectedBackground,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: FittedBox(
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Rebuild only the bell when notifications change. The active workspace
  /// page stays mounted and retains its current navigation and form state.
  Widget _notificationBell(WorkspaceSection selected) {
    final provider = widget.notificationsProvider;
    if (provider == null) return const SizedBox.shrink();

    return ListenableBuilder(
      listenable: provider,
      builder: (context, child) {
        final count = provider.unreadCount;
        final isSelected = selected == WorkspaceSection.notifications;
        final tooltip = count == 0
            ? 'Open notifications'
            : 'Open notifications ($count unread)';

        return IconButton(
          tooltip: tooltip,
          onPressed: () => _selectSection(WorkspaceSection.notifications),
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
          icon: Badge(
            isLabelVisible: count > 0,
            backgroundColor: AppColors.primary,
            textColor: AppColors.background,
            label: Text(count > 99 ? '99+' : '$count'),
            child: Icon(
              isSelected
                  ? Icons.notifications_rounded
                  : Icons.notifications_none_rounded,
            ),
          ),
        );
      },
    );
  }

  Widget _page(AppUser user, WorkspaceSection section) {
    final builder = widget.pageBuilders[section];
    if (builder != null) return Builder(builder: builder);

    if (section == WorkspaceSection.profile) {
      return _AccountProfile(user: user);
    }

    // Introductory views until the corresponding feature screens are wired.
    final (title, message) = switch (section) {
      WorkspaceSection.marketplace => (
          'Maayong adlaw, ${user.firstName}.',
          'Find fresh catch from local fishermen. Catch listings will '
              'appear here with prices, quantities, and pickup details.',
        ),
      WorkspaceSection.myRecords => (
          'Your catch records',
          'Keep your posted catches and their availability together '
              'in one place.',
        ),
      WorkspaceSection.reservations => user.isFisherman
          ? (
              'Your reservation requests',
              'Review buyer requests and confirm the quantity and '
                  'pickup arrangement before fulfilling an order.',
            )
          : (
              'Your reservations',
              'Follow your reservation requests and the fisherman’s '
                  'confirmation before arranging pickup.',
            ),
      WorkspaceSection.messages => (
          'Your conversations',
          'Keep questions about catches and pickup arrangements '
              'together with the person you are buying from or selling to.',
        ),
      WorkspaceSection.notifications => (
          'Your notifications',
          'Stay updated with nearby catches, reservation activity, '
              'and private messages.',
        ),
      WorkspaceSection.profile => ('', ''),
      WorkspaceSection.settings => (
          'Application settings',
          'Manage your account-specific notification preferences.',
        ),
    };

    return _WorkspaceContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 17,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 28),
          OutlinedButton(
            onPressed: () => _selectSection(WorkspaceSection.profile),
            child: const Text('View My Profile'),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceContent extends StatelessWidget {
  const _WorkspaceContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.all(constraints.maxWidth >= 800 ? 40 : 24),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        );
      },
    );
  }
}

class _AccountProfile extends StatelessWidget {
  const _AccountProfile({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final age = user.age;
    final details = <String, String>{
      'Full name': user.fullName,
      'Account role': user.role.label,
      'Contact number': user.contactNumber,
      'Email': user.hasEmail ? user.email : 'Not provided',
      'Birthdate':
          MaterialLocalizations.of(context).formatMediumDate(user.birthDate),
      if (age != null) 'Age': '$age years old',
      'Address': user.address,
    };

    return _WorkspaceContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Your account details',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'The information you provided when joining FishCon.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 28),
          for (final entry in details.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    entry.value,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: AppColors.divider),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
