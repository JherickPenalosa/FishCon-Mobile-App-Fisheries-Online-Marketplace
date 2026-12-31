import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/messages_provider.dart';
import '../providers/notifications_provider.dart';
import '../providers/orders_provider.dart';
import '../widgets/catch_photo.dart';

class WorkspaceAppearance {
  const WorkspaceAppearance(this.brand);
  final Widget brand;
  static Decoration background(bool light) => _TideBackground(light);
}

class _TideBackground extends Decoration {
  const _TideBackground(this.light);
  final bool light;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _TidePainter(light);
}

class _TidePainter extends BoxPainter {
  _TidePainter(this.light);
  final bool light;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    if (size.isEmpty) return;
    final bounds = offset & size;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: light
          ? const [Color(0xffd8f3f5), Color(0xfff6fafc), Color(0xffdceaff)]
          : const [Color(0xff103747), Color(0xff091b30), Color(0xff071421)],
    );
    canvas.drawRect(bounds, Paint()..shader = gradient.createShader(bounds));

    // Keep the waves anchored to the viewport as the content scrolls.
    canvas.save();
    canvas.clipRect(bounds);
    canvas.translate(offset.dx, offset.dy);
    final w = size.width;
    final h = size.height;
    final swell = (w * .15).clamp(70.0, 245.0);
    final gap = (h / 78).clamp(6.0, 14.0);
    final ink = light ? const Color(0xff087da0) : const Color(0xff50d9ed);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (var i = 0; i < 10; i++) {
      final d = (i - 4.5) * gap;
      pen.color = ink.withValues(alpha: .085 - (i - 4.5).abs() * .009);
      canvas.drawPath(
        Path()
          ..moveTo(-2, h * .23 + d)
          ..cubicTo(
            w * .36,
            h * .23 - swell + d,
            w * .51,
            h * .47 + d * 1.5,
            w + 2,
            h * .24 + d,
          )
          ..moveTo(-2, h * .69 + d)
          ..cubicTo(
            w * .34,
            h * .69 + swell + d,
            w * .65,
            h * .4 + d * .55,
            w + 2,
            h * .55 + d,
          )
          ..moveTo(-2, h * .99 + d)
          ..cubicTo(
            w * .42,
            h * .99 - swell + d * 1.4,
            w * .66,
            h * 1.1 + d,
            w + 2,
            h * .77 + d,
          ),
        pen,
      );
    }
    canvas.restore();
  }
}

class WorkspaceSidebar extends StatelessWidget {
  const WorkspaceSidebar({
    super.key,
    required this.collapsed,
    required this.toggle,
    required this.index,
    required this.select,
    required this.open,
    required this.route,
  });
  final bool collapsed;
  final VoidCallback toggle;
  final int index;
  final ValueChanged<int> select;
  final ValueChanged<String> open;
  final String? route;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return const SizedBox.shrink();
    final appearance = context.watch<WorkspaceAppearance>();
    final light = Theme.of(context).brightness == Brightness.light;
    final ink = light ? const Color(0xff183c52) : const Color(0xffcedfea);
    final accent = light ? const Color(0xff006484) : const Color(0xff64daff);
    final fisherman = user.isFisherman;
    final profile = fisherman ? 3 : 2;
    Widget link(
      String label,
      IconData icon,
      VoidCallback tap, {
      int? tab,
      String? path,
      int count = 0,
      Widget? avatar,
    }) {
      final active = path != null
          ? route == path
          : tab != null && route == '/' && index == tab;
      final color = active ? accent : ink;
      return Tooltip(
        message: collapsed ? label : '',
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Material(
            color: active ? accent.withValues(alpha: .15) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: tap,
              hoverColor: accent.withValues(alpha: .10),
              focusColor: accent.withValues(alpha: .18),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: collapsed ? 0 : 12,
                  vertical: 13,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    avatar ??
                        Badge.count(
                          count: count,
                          isLabelVisible: count > 0,
                          child: Icon(icon, size: 21, color: color),
                        ),
                    if (!collapsed) ...[
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: color,
                                fontSize: 15,
                                fontWeight: active || avatar != null
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            if (avatar != null)
                              Text(
                                user.role.label,
                                style: TextStyle(color: accent, fontSize: 13),
                              ),
                          ],
                        ),
                      ),
                      if (avatar != null)
                        Icon(Icons.chevron_right, color: ink, size: 17),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: collapsed ? 76 : 248,
      child: Material(
        color: light ? Colors.white : const Color(0xff07192b),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              children: [
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: light
                        ? const Color(0xffe5f6fa)
                        : const Color(0xff102d42),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!collapsed)
                        Expanded(
                          child: InkWell(
                            onTap: () => select(0),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: appearance.brand,
                            ),
                          ),
                        ),
                      IconButton(
                        tooltip: collapsed
                            ? 'Expand sidebar'
                            : 'Collapse sidebar',
                        onPressed: toggle,
                        icon: Icon(
                          collapsed ? Icons.menu : Icons.menu_open,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(top: 12),
                    children: [
                      link(
                        user.fullName,
                        Icons.person,
                        () => select(profile),
                        tab: profile,
                        avatar: CircleAvatar(
                          radius: 17,
                          backgroundColor: const Color(0xff16465f),
                          child: user.photoPath.isEmpty
                              ? Text(
                                  user.initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                )
                              : ClipOval(
                                  child: SizedBox.square(
                                    dimension: 34,
                                    child: CatchPhoto(path: user.photoPath),
                                  ),
                                ),
                        ),
                      ),
                      Divider(height: 32, color: ink.withValues(alpha: .15)),
                      link(
                        'Marketplace',
                        Icons.storefront_outlined,
                        () => select(0),
                        tab: 0,
                      ),
                      if (fisherman) ...[
                        link(
                          'My Records',
                          Icons.inventory_2_outlined,
                          () => select(1),
                          tab: 1,
                        ),
                        link(
                          'Buyers',
                          Icons.people_outline,
                          () => select(2),
                          tab: 2,
                        ),
                        link(
                          'Order Requests',
                          Icons.receipt_long_outlined,
                          () => open('/orders'),
                          path: '/orders',
                          count: context
                              .watch<OrdersProvider>()
                              .pendingCountFor(user.id),
                        ),
                        link(
                          'Add New Catch',
                          Icons.add_circle_outline,
                          () => open('/new'),
                          path: '/new',
                        ),
                      ] else ...[
                        link(
                          'My Orders',
                          Icons.receipt_long_outlined,
                          () => select(1),
                          tab: 1,
                        ),
                        link(
                          'My Requests',
                          Icons.campaign_outlined,
                          () => open('/requests'),
                          path: '/requests',
                        ),
                      ],
                      Divider(height: 32, color: ink.withValues(alpha: .15)),
                      link(
                        'Messages',
                        Icons.chat_bubble_outline,
                        () => open('/messages'),
                        path: '/messages',
                        count: context
                            .watch<MessagesProvider>()
                            .totalUnreadCount,
                      ),
                      link(
                        'Notifications',
                        Icons.notifications_outlined,
                        () => open('/notifications'),
                        path: '/notifications',
                        count: context
                            .watch<NotificationsProvider>()
                            .unreadCountFor(user.id),
                      ),
                    ],
                  ),
                ),
                Divider(color: ink.withValues(alpha: .15)),
                link(
                  'Settings',
                  Icons.settings_outlined,
                  () => open('/settings'),
                  path: '/settings',
                ),
                link('Log Out', Icons.logout, () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Log out of FishCon?'),
                      content: const Text('Any unsaved edits will be lost.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Log Out'),
                        ),
                      ],
                    ),
                  );
                  if (yes == true &&
                      context.mounted &&
                      auth.currentUser?.id == user.id) {
                    auth.logout();
                  }
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
