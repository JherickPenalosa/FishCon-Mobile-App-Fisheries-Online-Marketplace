import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/notifications_provider.dart';
import 'fishcon_brand.dart';

/// Shared header for authenticated FishCon screens.
///
/// Leave title empty to display the FishCon branding.
class FishConAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const FishConAppBar({
    super.key,
    required this.onSettingsPressed,
    required this.onNotificationsPressed,
    this.title,
    this.showBackButton = false,
    this.onBackPressed,
    this.isSettingsPage = false,
    this.isNotificationsPage = false,
  });

  final String? title;

  final VoidCallback onSettingsPressed;
  final VoidCallback onNotificationsPressed;

  final bool showBackButton;
  final VoidCallback? onBackPressed;

  final bool isSettingsPage;
  final bool isNotificationsPage;

  static const double _height = 76;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUser?.id;

    final unreadCount =
        context.select<NotificationsProvider, int>((provider) {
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

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: _height,
      titleSpacing: showBackButton ? 0 : 16,
      centerTitle: false,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppColors.headerStart,
              AppColors.headerEnd,
            ],
          ),
          border: Border(
            bottom: BorderSide(
              color: AppColors.border,
            ),
          ),
        ),
      ),
      leading: showBackButton
          ? IconButton(
              tooltip: 'Back',
              color: AppColors.textPrimary,
              onPressed: onBackPressed ??
                  () {
                    Navigator.of(context).maybePop();
                  },
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      title: hasTitle
          ? Text(
              pageTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            )
          : const FishConBrand(
              fontSize: 26,
              taglineFontSize: 10,
              alignment: CrossAxisAlignment.start,
            ),
      actions: [
        IconButton(
          tooltip: isSettingsPage
              ? 'Settings — current page'
              : 'Settings',
          color: AppColors.primary,
          disabledColor: AppColors.primary,
          onPressed: isSettingsPage ? null : onSettingsPressed,
          icon: const Icon(Icons.settings_outlined),
        ),
        IconButton(
          tooltip: isNotificationsPage
              ? '$notificationLabel — current page'
              : notificationLabel,
          color: AppColors.primary,
          disabledColor: AppColors.primary,
          onPressed:
              isNotificationsPage ? null : onNotificationsPressed,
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
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.headerEnd,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        unreadCount > 99 ? '99+' : '$unreadCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.onPrimary,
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