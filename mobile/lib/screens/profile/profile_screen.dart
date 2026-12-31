import 'change_password_screen.dart';
import '../../widgets/confirm_action.dart';
import '../../widgets/record_card.dart';
import '../../models/catch_listing.dart';
import '../../widgets/activity_strip.dart';
import '../../widgets/harbor_banner.dart';
import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/catch_order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/buyer_requests_provider.dart';
import '../../providers/catches_provider.dart';
import '../../providers/orders_provider.dart';
import '../../widgets/catch_photo.dart';
import '../../widgets/fishcon_app_bar.dart';

class ProfileActions {
  const ProfileActions(this.builder);
  final WidgetBuilder builder;
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onEditProfile,
    this.onBuyerRequestsPressed,
    this.onRecordSelected,
  });

  final VoidCallback onEditProfile;
  final VoidCallback? onBuyerRequestsPressed;
  final ValueChanged<CatchListing>? onRecordSelected;

  Future<void> _confirmLogout(BuildContext context) async {
    final userId = context.read<AuthProvider>().currentUser?.id;

    if (userId == null) {
      return;
    }

    final confirmed = await confirmAction(
      context,
      title: 'Log out?',
      message: 'You can log back in using your contact number and password.',
      action: 'Log Out',
      icon: Icons.logout,
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final auth = context.read<AuthProvider>();

    if (auth.currentUser?.id == userId) {
      auth.logout();
    }
  }

  Widget _detail(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: context.fishColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value.trim().isEmpty ? 'Not added' : value,
            style: TextStyle(
              color: context.fishColors.textPrimary,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final c = context.fishColors;
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
      decoration: BoxDecoration(
        color: c.light ? Colors.white : const Color(0xff11293b),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.light ? c.border : const Color(0xff29475b)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                title == 'Contact Information'
                    ? Icons.contact_mail_outlined
                    : Icons.anchor_rounded,
                color: c.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 30, color: c.divider),
          ...children,
        ],
      ),
    );
  }

  Widget _buyerRequestsShortcut(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Material(
        color: context.fishColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: context.fishColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 8,
          ),
          title: const Text(
            'My Buyer Requests',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Post what you need and view replies from fishermen.',
              style: TextStyle(
                color: context.fishColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          trailing: Icon(
            Icons.chevron_right,
            color: context.fishColors.primary,
          ),
          onTap: onBuyerRequestsPressed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final catches = context.watch<CatchesProvider>();
    final requests = context.watch<BuyerRequestsProvider>();
    final orders = context.watch<OrdersProvider>();

    final accountOrders = user.isFisherman
        ? orders.ordersForFisherman(user.id)
        : orders.ordersForBuyer(user.id);

    final completedOrders = accountOrders
        .where((order) => order.status == OrderStatus.completed)
        .length;

    final Map<String, int> statistics;

    final listings = user.isFisherman
        ? catches.listingsFor(user.id)
        : const <CatchListing>[];
    if (user.isFisherman) {
      statistics = {
        'Catch posts': listings.length,
        'Available listings': listings
            .where((listing) => listing.canOrder)
            .length,
        'Pending order requests': accountOrders
            .where((order) => order.isPending)
            .length,
        'Completed orders': completedOrders,
      };
    } else {
      final buyerRequests = requests.requestsFor(user.id);

      statistics = {
        'Buyer requests': buyerRequests.length,
        'Open requests': buyerRequests
            .where((request) => request.isOpen)
            .length,
        'Orders placed': accountOrders.length,
        'Completed orders': completedOrders,
      };
    }

    final desktop = WorkspaceColumns.desktop(context);
    final avatar = user.photoPath.trim().isEmpty
        ? CircleAvatar(
            radius: desktop ? 44 : 28,
            backgroundColor: context.fishColors.selectedBackground,
            foregroundColor: context.fishColors.primary,
            child: Text(
              user.initials,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
          )
        : ClipOval(
            child: SizedBox(
              width: desktop ? 88 : 56,
              height: desktop ? 88 : 56,
              child: CatchPhoto(
                path: user.photoPath,
                semanticLabel: '${user.fullName} profile photo',
              ),
            ),
          );
    final icons = user.isFisherman
        ? const [
            Icons.inventory_2_outlined,
            Icons.set_meal_outlined,
            Icons.pending_actions,
            Icons.task_alt,
          ]
        : const [
            Icons.campaign_outlined,
            Icons.access_time,
            Icons.shopping_bag_outlined,
            Icons.task_alt,
          ];
    return Scaffold(
      appBar: FishConAppBar(
        title: 'My Profile',
        onSettingsPressed: () {
          AccountShell.openSettings(context);
        },
        onNotificationsPressed: () {
          AccountShell.openNotifications(context);
        },
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktop ? 1180 : 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                HarborBanner(
                  heading: user.fullName,
                  description: [
                    user.role.label,
                    user.locationLabel,
                  ].where((item) => item.isNotEmpty).join('  |  '),
                  symbol: Icons.person_outline_rounded,
                  leading: avatar,
                  actions: [
                    FilledButton.icon(
                      onPressed: onEditProfile,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Profile'),
                    ),
                    if (context.watch<ProfileActions?>() case final actions?)
                      actions.builder(context)
                    else
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) =>
                                ChangePasswordScreen(accountId: user.id),
                          ),
                        ),
                        icon: const Icon(Icons.lock_outline, size: 18),
                        label: const Text('Change Password'),
                      ),
                  ],
                ),
                const Text(
                  'Activity Summary',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                ActivityStrip([
                  for (final (i, entry) in statistics.entries.indexed)
                    (icons[i], entry.key, entry.value.toString()),
                ]),
                if (user.isFisherman) ...[
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Recent Records',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => AccountShell.selectTab(context, 1),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        iconAlignment: IconAlignment.end,
                        label: const Text('View in My Records'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (listings.isEmpty)
                    const Text(
                      'Your recent catches will appear here after you publish a listing.',
                    )
                  else
                    WorkspaceColumns(
                      allowThree: true,
                      children: [
                        for (final listing in listings.take(3))
                          RecordCard(
                            key: ValueKey(listing.id),
                            listing: listing,
                            onTap: () => onRecordSelected != null
                                ? onRecordSelected!(listing)
                                : AccountShell.selectTab(context, 1),
                          ),
                      ],
                    ),
                ],

                WorkspaceColumns(
                  children: [
                    _section(
                      context,
                      title: 'Contact Information',
                      children: [
                        _detail(
                          context,
                          label: 'Contact number',
                          value: user.contactNumber,
                        ),
                        _detail(context, label: 'Email', value: user.email),
                      ],
                    ),
                    _section(
                      context,
                      title: user.isFisherman
                          ? 'Fishing / Pickup Details'
                          : 'Buyer Details',
                      children: [
                        if (user.isFisherman)
                          _detail(
                            context,
                            label: 'Usual pickup / landing location',
                            value: user.usualPickupLocation,
                          ),
                        if (user.isBuyer)
                          _detail(
                            context,
                            label: 'Business name',
                            value: user.businessName,
                          ),
                        _detail(
                          context,
                          label: 'Introduction',
                          value: user.introduction,
                        ),
                      ],
                    ),
                  ],
                ),
                if (user.isBuyer && onBuyerRequestsPressed != null)
                  _buyerRequestsShortcut(context),
                const SizedBox(height: 28),
                if (!desktop)
                  OutlinedButton(
                    onPressed: () => _confirmLogout(context),
                    child: const Text('Log Out'),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
