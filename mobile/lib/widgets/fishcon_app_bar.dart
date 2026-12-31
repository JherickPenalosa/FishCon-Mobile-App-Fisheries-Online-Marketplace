import '../app/workspace_sidebar.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/notifications_provider.dart';
import 'fishcon_brand.dart';

/// Shared header for authenticated FishCon screens.
///
/// Leave title empty to display the FishCon branding.
class FishConAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FishConAppBar({
    super.key,
    required this.onSettingsPressed,
    required this.onNotificationsPressed,
    this.title,
    this.onMessagesPressed,
    this.showBackButton = false,
    this.onBackPressed,
    this.isSettingsPage = false,
    this.isNotificationsPage = false,
  });

  final String? title;
  final VoidCallback? onMessagesPressed;

  final VoidCallback onSettingsPressed;
  final VoidCallback onNotificationsPressed;

  final bool showBackButton;
  final VoidCallback? onBackPressed;

  final bool isSettingsPage;
  final bool isNotificationsPage;

  static const double _height = 64;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUser?.id;

    final unreadCount = context.select<NotificationsProvider, int>((provider) {
      if (userId == null) {
        return 0;
      }

      return provider.unreadCountFor(userId);
    });

    final pageTitle = title?.trim();
    final hasTitle = pageTitle != null && pageTitle.isNotEmpty;

    final notificationLabel = unreadCount == 0
        ? 'Notifications'
        : 'Notifications, $unreadCount unread';

    final desktop =
        context.watch<WorkspaceAppearance?>() != null &&
        MediaQuery.sizeOf(context).width >= 900;
    if (desktop) {
      return WorkspaceHeader(
        title: pageTitle ?? 'FishCon',
        back: showBackButton
            ? onBackPressed ?? () => Navigator.of(context).maybePop()
            : null,
      );
    }
    final c = context.fishColors;
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: _height,
      titleSpacing: showBackButton ? 0 : 16,
      centerTitle: false,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: c.light
                ? const [Color(0xfff6fcff), Color(0xffc6edf3)]
                : const [Color(0xff102d42), Color(0xff08475e)],
          ),
          border: Border(bottom: BorderSide(color: c.divider)),
        ),
        child: CustomPaint(
          painter: _TideLines(c.primary.withValues(alpha: .14)),
          child: const SizedBox.expand(),
        ),
      ),
      leading: showBackButton
          ? IconButton(
              tooltip: 'Back',
              color: c.textPrimary,
              onPressed:
                  onBackPressed ??
                  () {
                    Navigator.of(context).maybePop();
                  },
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      title: hasTitle
          ? Row(
              children: [
                if (!showBackButton &&
                    MediaQuery.sizeOf(context).width >= 350) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      WorkspaceHeader.iconFor(pageTitle),
                      color: c.onPrimary,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    pageTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            )
          : const FishConBrand(
              fontSize: 26,
              taglineFontSize: 10,
              alignment: CrossAxisAlignment.start,
            ),
      actions: [
        if (onMessagesPressed != null)
          IconButton(
            tooltip: 'Messages',
            onPressed: onMessagesPressed,
            icon: Icon(Icons.mail_outline, color: c.primary),
          ),
        if (!isSettingsPage)
          IconButton(
            tooltip: 'Settings',
            color: c.primary,
            onPressed: onSettingsPressed,
            icon: const Icon(Icons.settings_outlined),
          ),
        if (!isNotificationsPage)
          IconButton(
            tooltip: notificationLabel,
            color: c.primary,
            onPressed: onNotificationsPressed,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (unreadCount > 0)
                  Positioned(
                    top: -8,
                    right: -8,
                    child: ExcludeSemantics(
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.surface, width: 1.5),
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: c.onPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}

class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader({super.key, required this.title, this.back});
  final String title;
  final VoidCallback? back;
  IconData get icon => iconFor(title);
  static IconData iconFor(String title) => switch (title) {
    'Marketplace' => Icons.storefront_rounded,
    'My Records' => Icons.inventory_2_outlined,
    'Find Buyers' => Icons.groups_outlined,
    'Order Requests' ||
    'My Orders' ||
    'Order Details' ||
    'Order Summary' => Icons.receipt_long_outlined,
    'Add New Catch' => Icons.add_circle_outline,
    'Catch Details' || 'Edit Catch' => Icons.set_meal_outlined,
    'Settings' => Icons.tune_rounded,
    'Notifications' => Icons.notifications_active_outlined,
    'My Profile' ||
    'Edit Profile' ||
    'Account Details' => Icons.account_circle_outlined,
    'Change Password' => Icons.lock_outline,
    'New Buyer Request' ||
    'Edit Buyer Request' ||
    'Buyer Request' ||
    'My Buyer Requests' ||
    'Buyer Request Details' => Icons.assignment_outlined,
    _ => Icons.forum_outlined,
  };
  @override
  Widget build(BuildContext context) {
    final c = context.fishColors;
    return Material(
      color: c.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: FishConAppBar._height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: c.light
                  ? const [Color(0xfff6fcff), Color(0xffc6edf3)]
                  : const [Color(0xff102d42), Color(0xff08475e)],
            ),
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: CustomPaint(
            painter: _TideLines(c.primary.withValues(alpha: .15)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          icon,
                          color: c.light
                              ? Colors.white
                              : const Color(0xff062439),
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.6,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      if (back != null)
                        TextButton.icon(
                          key: ValueKey(c.light),
                          onPressed: back,
                          style: TextButton.styleFrom(
                            backgroundColor: c.light
                                ? c.surface
                                : const Color(0xff10445c),
                            foregroundColor: c.light
                                ? c.primary
                                : const Color(0xffa7f5f3),
                            side: BorderSide(
                              color: c.light
                                  ? c.border
                                  : const Color(0xff368196),
                            ),
                          ),
                          icon: const Icon(Icons.arrow_back, size: 18),
                          label: const Text('Back'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TideLines extends CustomPainter {
  const _TideLines(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.clipRect(Offset.zero & size);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (double y = 0; y < 90; y += 8) {
      canvas.drawPath(
        Path()
          ..moveTo(w - 490, 82 + y)
          ..cubicTo(w - 250, -70 + y, w - 210, 95 + y, w + 15, -25 + y),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_TideLines old) => color != old.color;
}
