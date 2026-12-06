import 'package:flutter/material.dart';

import 'models/app_notification.dart';
import 'providers/auth_provider.dart';
import 'providers/catches_provider.dart';
import 'providers/comments_provider.dart';
import 'providers/messages_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/reservations_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/account_security_screen.dart';
import 'screens/catch_comments_screen.dart';
import 'screens/catch_details_screen.dart';
import 'screens/catch_form_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/my_records_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reservation_details_screen.dart';
import 'screens/reservation_form_screen.dart';
import 'screens/reservations_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/workspace_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

/// Owns shared session data and connects the workspace feature screens.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

/// Child screens available from a selected catch.
enum _MarketplaceForm {
  none,
  editCatch,
  reserveCatch,
  messageFisherman,
  discussion,
}

class _MyAppState extends State<MyApp> {
  final AuthProvider _authProvider = AuthProvider();
  late final SettingsProvider _settingsProvider;
  late final NotificationsProvider _notificationsProvider;
  late final CatchesProvider _catchesProvider;
  late final ReservationsProvider _reservationsProvider;
  late final MessagesProvider _messagesProvider;
  late final CommentsProvider _commentsProvider;

  // Marketplace navigation.
  String? _selectedCatchId;
  _MarketplaceForm _marketplaceForm = _MarketplaceForm.none;
  String? _marketplaceParticipantId;

  // My Records navigation.
  String? _selectedRecordId;
  bool _isRecordFormOpen = false;
  bool _isRecordDiscussionOpen = false;

  // Buyer orders and fisherman order requests navigation.
  String? _selectedReservationId;

  // Inbox navigation is independent of Marketplace chat navigation.
  String? _selectedParticipantId;

  // Notification destinations are independent of the other workspace pages.
  AppNotification? _selectedNotification;
  _MarketplaceForm _notificationCatchForm = _MarketplaceForm.none;
  String? _notificationParticipantId;

  @override
  void initState() {
    super.initState();
    _settingsProvider = SettingsProvider(authProvider: _authProvider);
    _notificationsProvider = NotificationsProvider(
      authProvider: _authProvider,
      settingsProvider: _settingsProvider,
    );
    _catchesProvider = CatchesProvider(
      authProvider: _authProvider,
      notificationsProvider: _notificationsProvider,
    );
    _reservationsProvider = ReservationsProvider(
      authProvider: _authProvider,
      catchesProvider: _catchesProvider,
      notificationsProvider: _notificationsProvider,
    );
    _messagesProvider = MessagesProvider(
      authProvider: _authProvider,
      notificationsProvider: _notificationsProvider,
    );
    _commentsProvider = CommentsProvider(
      authProvider: _authProvider,
      catchesProvider: _catchesProvider,
      notificationsProvider: _notificationsProvider,
    );
  }

  // ==========================================================
  // AUTHENTICATION AND SESSION
  // ==========================================================

  /// Reset navigation, not data, after login or logout.
  void _refreshHome() {
    if (!mounted) return;
    setState(() {
      _selectedCatchId = null;
      _marketplaceForm = _MarketplaceForm.none;
      _selectedRecordId = null;
      _isRecordFormOpen = false;
      _isRecordDiscussionOpen = false;
      _selectedReservationId = null;
      _selectedParticipantId = null;
      _marketplaceParticipantId = null;
      _selectedNotification = null;
      _notificationCatchForm = _MarketplaceForm.none;
      _notificationParticipantId = null;
    });
  }

  bool get _isFisherman =>
      _authProvider.currentUser?.isFisherman ?? false;

  bool _canManageCatch(String listingId) {
    final user = _authProvider.currentUser;
    final listing = _catchesProvider.listingById(listingId);
    return user != null &&
        user.isFisherman &&
        listing != null &&
        listing.belongsTo(user.id);
  }

  bool _canRequestCatch(String listingId) {
    final user = _authProvider.currentUser;
    final listing = _catchesProvider.listingById(listingId);
    return user != null &&
        user.isBuyer &&
        listing != null &&
        listing.isAvailable &&
        !listing.belongsTo(user.id);
  }

  // ==========================================================
  // MARKETPLACE NAVIGATION
  // ==========================================================

  void _openCatch(String listingId) {
    if (!mounted || !_authProvider.isLoggedIn) return;
    if (_catchesProvider.listingById(listingId) == null) return;
    setState(() {
      _selectedCatchId = listingId;
      _marketplaceForm = _MarketplaceForm.none;
      _marketplaceParticipantId = null;
    });
  }

  void _closeCatch() {
    if (!mounted) return;
    setState(() {
      _selectedCatchId = null;
      _marketplaceForm = _MarketplaceForm.none;
      _marketplaceParticipantId = null;
    });
  }

  void _editMarketplaceCatch(String listingId) {
    if (!mounted || !_canManageCatch(listingId)) return;
    setState(() {
      _selectedCatchId = listingId;
      _marketplaceForm = _MarketplaceForm.editCatch;
    });
  }

  void _openReservationForm(String listingId) {
    if (!mounted || !_canRequestCatch(listingId)) return;
    setState(() {
      _selectedCatchId = listingId;
      _marketplaceForm = _MarketplaceForm.reserveCatch;
    });
  }

  /// Opens a buyer's chat with the owner of the currently selected catch.
  void _openMarketplaceChat(String participantId) {
    if (!mounted) return;
    final user = _authProvider.currentUser;
    final selectedId = _selectedCatchId;
    if (user == null || !user.isBuyer || selectedId == null) return;

    final listing = _catchesProvider.listingById(selectedId);
    if (listing == null ||
        listing.fishermanId != participantId ||
        !_messagesProvider.canMessage(participantId)) {
      return;
    }

    setState(() {
      _marketplaceParticipantId = participantId;
      _marketplaceForm = _MarketplaceForm.messageFisherman;
    });
  }

  void _openMarketplaceDiscussion(String listingId) {
    if (!mounted ||
        _selectedCatchId != listingId ||
        !_commentsProvider.canViewDiscussion(listingId)) {
      return;
    }
    setState(() {
      _marketplaceForm = _MarketplaceForm.discussion;
      _marketplaceParticipantId = null;
    });
  }

  /// Closing a form, chat or discussion returns to catch details.
  void _closeMarketplaceForm() {
    if (!mounted) return;
    setState(() {
      _marketplaceForm = _MarketplaceForm.none;
      _marketplaceParticipantId = null;
    });
  }

  Widget _buildMarketplace(BuildContext context) {
    final selectedId = _selectedCatchId;
    final form = _marketplaceForm;
    final participantId = _marketplaceParticipantId;
    final showChat = selectedId != null &&
        form == _MarketplaceForm.messageFisherman &&
        participantId != null;
    final showForm = selectedId != null &&
        (form == _MarketplaceForm.editCatch ||
            form == _MarketplaceForm.reserveCatch);

    final showDiscussion = selectedId != null &&
        form == _MarketplaceForm.discussion;

    return IndexedStack(
      index: showForm || showChat || showDiscussion
          ? 2
          : (selectedId == null ? 0 : 1),
      children: [
        MarketplaceScreen(
          key: const ValueKey('marketplace_feed'),
          authProvider: _authProvider,
          catchesProvider: _catchesProvider,
          onCatchSelected: _openCatch,
        ),
        if (selectedId != null)
          CatchDetailsScreen(
            key: ValueKey('marketplace_details_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeCatch,
            onEditCatch: _editMarketplaceCatch,
            onRequestReservation: _openReservationForm,
            onMessageFisherman: _openMarketplaceChat,
            commentsProvider: _commentsProvider,
            onOpenDiscussion: _openMarketplaceDiscussion,
          ),
        if (selectedId != null && form == _MarketplaceForm.discussion)
          CatchCommentsScreen(
            key: ValueKey('marketplace_discussion_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            commentsProvider: _commentsProvider,
            onBack: _closeMarketplaceForm,
          ),
        if (selectedId != null && form == _MarketplaceForm.editCatch)
          CatchFormScreen(
            key: ValueKey('marketplace_editor_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeMarketplaceForm,
            onSaved: _closeMarketplaceForm,
          ),
        if (selectedId != null && form == _MarketplaceForm.reserveCatch)
          ReservationFormScreen(
            key: ValueKey('marketplace_reservation_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            reservationsProvider: _reservationsProvider,
            onBack: _closeMarketplaceForm,
            onSaved: _closeMarketplaceForm,
          ),
        if (selectedId != null &&
            form == _MarketplaceForm.messageFisherman &&
            participantId != null)
          ChatScreen(
            key: ValueKey('marketplace_chat_$participantId'),
            participantId: participantId,
            authProvider: _authProvider,
            messagesProvider: _messagesProvider,
            onBack: _closeMarketplaceForm,
          ),
      ],
    );
  }

  // ==========================================================
  // MY RECORDS NAVIGATION
  // ==========================================================

  void _openRecord(String listingId) {
    if (!mounted || !_canManageCatch(listingId)) return;
    setState(() {
      _selectedRecordId = listingId;
      _isRecordFormOpen = false;
      _isRecordDiscussionOpen = false;
    });
  }

  void _closeRecord() {
    if (!mounted) return;
    setState(() {
      _selectedRecordId = null;
      _isRecordFormOpen = false;
      _isRecordDiscussionOpen = false;
    });
  }

  void _openPostCatch() {
    if (!mounted || !_isFisherman) return;
    setState(() {
      _selectedRecordId = null;
      _isRecordFormOpen = true;
      _isRecordDiscussionOpen = false;
    });
  }

  void _editRecord(String listingId) {
    if (!mounted || !_canManageCatch(listingId)) return;
    setState(() {
      _selectedRecordId = listingId;
      _isRecordFormOpen = true;
      _isRecordDiscussionOpen = false;
    });
  }

  /// Creation returns to the list; editing returns to catch details.
  void _closeRecordForm() {
    if (!mounted) return;
    setState(() => _isRecordFormOpen = false);
  }

  void _openRecordDiscussion(String listingId) {
    if (!mounted ||
        _selectedRecordId != listingId ||
        !_canManageCatch(listingId) ||
        !_commentsProvider.canViewDiscussion(listingId)) {
      return;
    }
    setState(() {
      _isRecordFormOpen = false;
      _isRecordDiscussionOpen = true;
    });
  }

  void _closeRecordDiscussion() {
    if (!mounted) return;
    setState(() => _isRecordDiscussionOpen = false);
  }

  Widget _buildMyRecords(BuildContext context) {
    final selectedId = _selectedRecordId;
    final showDiscussion = selectedId != null && _isRecordDiscussionOpen;
    final int activeIndex;
    if (showDiscussion) {
      activeIndex = 2;
    } else if (_isRecordFormOpen) {
      activeIndex = selectedId == null ? 1 : 2;
    } else {
      activeIndex = selectedId == null ? 0 : 1;
    }

    return IndexedStack(
      index: activeIndex,
      children: [
        MyRecordsScreen(
          key: const ValueKey('my_records_feed'),
          authProvider: _authProvider,
          catchesProvider: _catchesProvider,
          onCatchSelected: _openRecord,
          onPostCatch: _openPostCatch,
        ),
        if (selectedId != null)
          CatchDetailsScreen(
            key: ValueKey('record_details_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeRecord,
            onEditCatch: _editRecord,
            commentsProvider: _commentsProvider,
            onOpenDiscussion: _openRecordDiscussion,
          ),
        if (selectedId != null && _isRecordDiscussionOpen)
          CatchCommentsScreen(
            key: ValueKey('record_discussion_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            commentsProvider: _commentsProvider,
            onBack: _closeRecordDiscussion,
          ),
        if (_isRecordFormOpen)
          CatchFormScreen(
            key: ValueKey('record_form_${selectedId ?? 'new'}'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeRecordForm,
            onSaved: _closeRecordForm,
          ),
      ],
    );
  }

  // ==========================================================
  // RESERVATION NAVIGATION
  // ==========================================================

  void _openReservation(String reservationId) {
    if (!mounted || !_authProvider.isLoggedIn) return;
    // The provider only returns records visible to the acting account.
    if (_reservationsProvider.reservationById(reservationId) == null) {
      return;
    }
    setState(() => _selectedReservationId = reservationId);
  }

  void _closeReservation() {
    if (!mounted) return;
    setState(() => _selectedReservationId = null);
  }

  Widget _buildReservations(BuildContext context) {
    final selectedId = _selectedReservationId;

    // Retain the list's search and filters when opening reservation details.
    return IndexedStack(
      index: selectedId == null ? 0 : 1,
      children: [
        ReservationsScreen(
          key: const ValueKey('reservations_feed'),
          authProvider: _authProvider,
          reservationsProvider: _reservationsProvider,
          onReservationSelected: _openReservation,
        ),
        if (selectedId != null)
          ReservationDetailsScreen(
            key: ValueKey('reservation_details_$selectedId'),
            reservationId: selectedId,
            authProvider: _authProvider,
            reservationsProvider: _reservationsProvider,
            onBack: _closeReservation,
          ),
      ],
    );
  }

  // ==========================================================
  // MESSAGING NAVIGATION
  // ==========================================================

  void _openConversation(String participantId) {
    if (!mounted || !_messagesProvider.canMessage(participantId)) return;
    setState(() => _selectedParticipantId = participantId);
  }

  void _closeConversation() {
    if (!mounted) return;
    setState(() => _selectedParticipantId = null);
  }

  Widget _buildMessages(BuildContext context) {
    final participantId = _selectedParticipantId;

    // Keep the inbox mounted while the selected chat is open.
    // Only mount the chat when it is the visible child.
    return IndexedStack(
      index: participantId == null ? 0 : 1,
      children: [
        MessagesScreen(
          key: const ValueKey('messages_feed'),
          authProvider: _authProvider,
          messagesProvider: _messagesProvider,
          onConversationSelected: _openConversation,
        ),
        if (participantId != null)
          ChatScreen(
            key: ValueKey('inbox_chat_$participantId'),
            participantId: participantId,
            authProvider: _authProvider,
            messagesProvider: _messagesProvider,
            onBack: _closeConversation,
          ),
      ],
    );
  }

  // ==========================================================
  // NOTIFICATION NAVIGATION
  // ==========================================================

  void _showNotificationFeedback(BuildContext context, String message) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Never trust a target ID simply because it came from a notification.
  void _openNotification(BuildContext context, AppNotification notification) {
    if (!mounted || !context.mounted) return;
    final user = _authProvider.currentUser;
    final owned = _notificationsProvider.notificationById(notification.id);
    if (user == null || owned == null || !owned.belongsTo(user.id)) {
      _showNotificationFeedback(
        context,
        'Notification not found or access denied.',
      );
      return;
    }

    final available = switch (owned.target) {
      NotificationTarget.catchListing => owned.isDiscussionEvent
          ? _commentsProvider.canViewDiscussion(owned.targetId)
          : _canRequestCatch(owned.targetId),
      NotificationTarget.reservation =>
        _reservationsProvider.reservationById(owned.targetId) != null,
      NotificationTarget.conversation =>
        _messagesProvider.canMessage(owned.targetId),
    };

    if (!available) {
      _showNotificationFeedback(
        context,
        'This activity is no longer available or you do not have access.',
      );
      return;
    }

    setState(() {
      _selectedNotification = owned;
      _notificationCatchForm = _MarketplaceForm.none;
      _notificationParticipantId = null;
    });
  }

  void _closeNotification() {
    if (!mounted) return;
    setState(() {
      _selectedNotification = null;
      _notificationCatchForm = _MarketplaceForm.none;
      _notificationParticipantId = null;
    });
  }

  void _openNotificationDiscussion(String listingId) {
    final selected = _selectedNotification;
    if (!mounted ||
        selected == null ||
        selected.target != NotificationTarget.catchListing ||
        selected.targetId != listingId ||
        !_commentsProvider.canViewDiscussion(listingId)) {
      return;
    }
    setState(() {
      _notificationCatchForm = _MarketplaceForm.discussion;
      _notificationParticipantId = null;
    });
  }

  void _openNotificationReservationForm(String listingId) {
    final selected = _selectedNotification;
    if (!mounted ||
        selected == null ||
        selected.target != NotificationTarget.catchListing ||
        selected.targetId != listingId ||
        !_canRequestCatch(listingId)) {
      return;
    }
    setState(() {
      _notificationCatchForm = _MarketplaceForm.reserveCatch;
      _notificationParticipantId = null;
    });
  }

  void _openNotificationChat(String participantId) {
    final selected = _selectedNotification;
    final user = _authProvider.currentUser;
    if (!mounted ||
        user == null ||
        !user.isBuyer ||
        selected == null ||
        selected.target != NotificationTarget.catchListing) {
      return;
    }
    final listing = _catchesProvider.listingById(selected.targetId);
    if (listing == null ||
        listing.fishermanId != participantId ||
        !_messagesProvider.canMessage(participantId)) {
      return;
    }
    setState(() {
      _notificationCatchForm = _MarketplaceForm.messageFisherman;
      _notificationParticipantId = participantId;
    });
  }

  void _closeNotificationCatchForm() {
    if (!mounted) return;
    setState(() {
      _notificationCatchForm = _MarketplaceForm.none;
      _notificationParticipantId = null;
    });
  }

  Widget _buildNotificationDestination(AppNotification notification) {
    final id = notification.targetId;
    switch (notification.target) {
      case NotificationTarget.catchListing:
        if (notification.isDiscussionEvent ||
            _notificationCatchForm == _MarketplaceForm.discussion) {
          return CatchCommentsScreen(
            key: ValueKey('notification_discussion_${notification.id}_$id'),
            listingId: id,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            commentsProvider: _commentsProvider,
            onBack: notification.isDiscussionEvent
                ? _closeNotification
                : _closeNotificationCatchForm,
          );
        }
        final participantId = _notificationParticipantId;
        if (_notificationCatchForm == _MarketplaceForm.reserveCatch) {
          return ReservationFormScreen(
            key: ValueKey('notification_reserve_$id'),
            listingId: id,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            reservationsProvider: _reservationsProvider,
            onBack: _closeNotificationCatchForm,
            onSaved: _closeNotificationCatchForm,
          );
        }
        if (_notificationCatchForm == _MarketplaceForm.messageFisherman &&
            participantId != null) {
          return ChatScreen(
            key: ValueKey('notification_catch_chat_$participantId'),
            participantId: participantId,
            authProvider: _authProvider,
            messagesProvider: _messagesProvider,
            onBack: _closeNotificationCatchForm,
          );
        }
        return CatchDetailsScreen(
          key: ValueKey('notification_catch_$id'),
          listingId: id,
          authProvider: _authProvider,
          catchesProvider: _catchesProvider,
          onBack: _closeNotification,
          onRequestReservation: _openNotificationReservationForm,
          onMessageFisherman: _openNotificationChat,
          commentsProvider: _commentsProvider,
          onOpenDiscussion: _openNotificationDiscussion,
        );
      case NotificationTarget.reservation:
        return ReservationDetailsScreen(
          key: ValueKey('notification_reservation_$id'),
          reservationId: id,
          authProvider: _authProvider,
          reservationsProvider: _reservationsProvider,
          onBack: _closeNotification,
        );
      case NotificationTarget.conversation:
        return ChatScreen(
          key: ValueKey('notification_chat_$id'),
          participantId: id,
          authProvider: _authProvider,
          messagesProvider: _messagesProvider,
          onBack: _closeNotification,
        );
    }
  }

  Widget _buildNotifications(BuildContext context) {
    final selected = _selectedNotification;
    // Retain the notification filters while a destination is open.
    // Only mount the destination when it is visible.
    return IndexedStack(
      index: selected == null ? 0 : 1,
      children: [
        NotificationsScreen(
          key: const ValueKey('notifications_feed'),
          authProvider: _authProvider,
          notificationsProvider: _notificationsProvider,
          onNotificationSelected: (notification) =>
              _openNotification(context, notification),
        ),
        if (selected != null) _buildNotificationDestination(selected),
      ],
    );
  }

  // ==========================================================
  // PROFILE NAVIGATION
  // ==========================================================

  Widget _buildProfile(BuildContext context) {
    return _ProfileWorkspace(authProvider: _authProvider);
  }

  // ==========================================================
  // APPLICATION SETTINGS
  // ==========================================================

  Widget _buildSettings(BuildContext context) {
    return SettingsScreen(
      authProvider: _authProvider,
      settingsProvider: _settingsProvider,
    );
  }

  // ==========================================================
  // PROVIDER CLEANUP
  // ==========================================================

  @override
  void dispose() {
    // Dispose dependent providers before their shared dependencies.
    _commentsProvider.dispose();
    _messagesProvider.dispose();
    _reservationsProvider.dispose();
    _catchesProvider.dispose();
    _notificationsProvider.dispose();
    _settingsProvider.dispose();
    _authProvider.dispose();
    super.dispose();
  }

  // ==========================================================
  // APPLICATION ROOT
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final user = _authProvider.currentUser;

    return MaterialApp(
      title: 'FishCon | Fresh Catch. Better Market.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: user == null
          ? LandingScreen(
              key: const ValueKey('landing'),
              authProvider: _authProvider,
              heroImagePath: 'assets/images/landing/fishcon_hero.png',
              onAuthenticated: (_) => _refreshHome(),
            )
          : WorkspaceScreen(
              key: ValueKey('workspace_${user.id}'),
              authProvider: _authProvider,
              onLoggedOut: _refreshHome,
              notificationsProvider: _notificationsProvider,
              pageBuilders: {
                WorkspaceSection.marketplace: _buildMarketplace,
                if (user.isFisherman)
                  WorkspaceSection.myRecords: _buildMyRecords,
                WorkspaceSection.reservations: _buildReservations,
                WorkspaceSection.messages: _buildMessages,
                WorkspaceSection.notifications: _buildNotifications,
                WorkspaceSection.profile: _buildProfile,
                WorkspaceSection.settings: _buildSettings,
              },
            ),
    );
  }
}

/// Keeps profile navigation scoped to the current workspace section.
/// Leaving this section unmounts any editor and discards unsaved changes.
class _ProfileWorkspace extends StatefulWidget {
  const _ProfileWorkspace({required this.authProvider});

  final AuthProvider authProvider;

  @override
  State<_ProfileWorkspace> createState() => _ProfileWorkspaceState();
}

/// Only one profile destination can be active at a time.
enum _ProfileDestination { view, edit, security }

class _ProfileWorkspaceState extends State<_ProfileWorkspace> {
  _ProfileDestination _destination = _ProfileDestination.view;

  void _openProfileEditor() {
    if (!mounted || !widget.authProvider.isLoggedIn) {
      return;
    }
    setState(() => _destination = _ProfileDestination.edit);
  }

  void _openAccountSecurity() {
    if (!mounted || !widget.authProvider.isLoggedIn) {
      return;
    }
    setState(() => _destination = _ProfileDestination.security);
  }

  void _returnToProfile() {
    if (!mounted) {
      return;
    }
    setState(() => _destination = _ProfileDestination.view);
  }

  @override
  Widget build(BuildContext context) {
    switch (_destination) {
      case _ProfileDestination.edit:
        return EditProfileScreen(
          key: const ValueKey('profile_editor'),
          authProvider: widget.authProvider,
          onBack: _returnToProfile,
          onSaved: _returnToProfile,
        );
      case _ProfileDestination.security:
        return AccountSecurityScreen(
          key: const ValueKey('account_security'),
          authProvider: widget.authProvider,
          onBack: _returnToProfile,
          onSaved: _returnToProfile,
        );
      case _ProfileDestination.view:
        return ProfileScreen(
          key: const ValueKey('profile_view'),
          authProvider: widget.authProvider,
          onEditProfile: _openProfileEditor,
          onOpenAccountSecurity: _openAccountSecurity,
        );
    }
  }
}
