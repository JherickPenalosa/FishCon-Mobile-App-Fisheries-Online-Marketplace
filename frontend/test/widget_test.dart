import 'package:mobile/widgets/harbor_banner.dart';
import 'package:frontend/widgets/network_notice.dart';
import 'package:mobile/widgets/fishcon_app_bar.dart';
import 'package:mobile/providers/messages_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/screens/landing_screen.dart';
import 'package:mobile/data/sample_users.dart';
import 'package:mobile/models/post_comment.dart';
import 'package:mobile/providers/buyer_requests_provider.dart';
import 'package:mobile/providers/catches_provider.dart';
import 'package:mobile/providers/comments_provider.dart';
import 'package:mobile/providers/orders_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'Browser theme follows login, settings and logout for both roles',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1360, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MyApp());
      final auth = tester
          .widget<LandingScreen>(find.byType(LandingScreen))
          .authProvider;

      Future<void> login(String number, Brightness expected) async {
        expect(auth.login(identifier: number, password: 'FishCon123'), isNull);
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(WorkspaceHeader))).brightness,
          expected,
        );
      }

      await tester.tap(find.byTooltip('Switch to light mode'));
      await tester.pumpAndSettle();
      await login('09123456789', Brightness.light);
      auth.logout();
      await tester.pumpAndSettle();
      await login('09123456790', Brightness.light);
      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light workspace'));
      await tester.pumpAndSettle();
      auth.logout();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to light mode'), findsOneWidget);
      await login('09123456789', Brightness.dark);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Desktop destinations put task banners below the toolbar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(980, 850);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    final auth = tester
        .widget<LandingScreen>(find.byType(LandingScreen))
        .authProvider;
    expect(
      auth.login(identifier: '09123456789', password: 'FishCon123'),
      isNull,
    );
    await tester.pumpAndSettle();
    Future<void> click(String label) async {
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
    }

    for (final label in [
      auth.currentUser!.fullName,
      'Marketplace',
      'My Records',
      'Buyers',
      'Order Requests',
      'Add New Catch',
      'Messages',
      'Notifications',
      'Settings',
    ]) {
      await click(label);
      final banner = find.byType(HarborBanner);
      expect(banner, findsOneWidget, reason: label);
      expect(
        tester.getTopLeft(banner).dy,
        greaterThan(tester.getBottomLeft(find.byType(WorkspaceHeader)).dy),
      );
      if (label == auth.currentUser!.fullName) {
        expect(find.text('Activity Summary'), findsOneWidget);
        expect(find.text('Change Password'), findsOneWidget);
        expect(find.text('Catch posts'), findsOneWidget);
      }
      if (label == 'Marketplace') {
        await click('Available only');
        expect(find.text('2 listings'), findsOneWidget);
        await click('Newest first');
        await click('Lowest price');
        expect(find.text('Lowest price'), findsOneWidget);
        await click('Arrived');
        await click('Arrived');
        await click('Available only');
      }
      if (label == 'My Records') {
        await click('All statuses');
        await tester.tap(find.text('Sold out').last);
        await tester.pumpAndSettle();
        expect(find.text('Filtered records'), findsOneWidget);
        await click('Clear filter');
      }
      if (label == 'Buyers') {
        await click('Budget listed');
        expect(find.text('2 requests'), findsOneWidget);
        await click('Budget listed');
      }
      if (label == 'Order Requests') {
        await click('Review pending orders');
        expect(find.text('See all orders'), findsOneWidget);
      }
    }
    await click('Light workspace');
    await click('Restore defaults');
    await click('Cancel');
    expect(
      Theme.of(tester.element(find.byType(HarborBanner))).brightness,
      Brightness.light,
    );
    await click('Restore defaults');
    await click('Restore settings');
    expect(
      Theme.of(tester.element(find.byType(HarborBanner))).brightness,
      Brightness.dark,
    );
    await click('Light workspace');
    await click('Marketplace');
    expect(
      Theme.of(tester.element(find.byType(HarborBanner))).brightness,
      Brightness.light,
    );
    tester.view.physicalSize = const Size(390, 800);
    await tester.pumpAndSettle();
    expect(find.byType(HarborBanner), findsOneWidget);
    expect(
      tester.getSize(find.byType(HarborBanner)).width,
      lessThanOrEqualTo(390),
    );
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Offline notice preserves the current draft through reconnect', (
    tester,
  ) async {
    late ValueChanged<bool> change;
    bool detached = false;
    await tester.pumpWidget(
      MaterialApp(
        home: NetworkNotice(
          observe: (listener) {
            change = listener;
            return () => detached = true;
          },
          child: const Scaffold(body: TextField()),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Bangus');
    change(true);
    await tester.pump();
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    change(false);
    await tester.pump();
    expect(find.byIcon(Icons.wifi_off_rounded), findsNothing);
    expect(find.text('Bangus'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(detached, isTrue);
  });

  testWidgets(
    'Buyer orders and fisherman replies to a request across sessions',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1360, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MyApp());
      final landing = find.byType(LandingScreen);
      final auth = tester.widget<LandingScreen>(landing).authProvider;
      final context = tester.element(landing);
      final messages = context.read<MessagesProvider>();
      final orders = context.read<OrdersProvider>();
      final requests = context.read<BuyerRequestsProvider>();
      final comments = context.read<CommentsProvider>();
      final listing = context
          .read<CatchesProvider>()
          .listingsFor(SampleUsers.fishermanId)
          .firstWhere((l) => l.canOrder);
      expect(
        auth.login(identifier: '09123456790', password: 'FishCon123'),
        isNull,
      );
      await tester.pumpAndSettle();
      expect(find.text('My Orders'), findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
      expect(find.text('2 / 6'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.menu_open));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light workspace'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marketplace').first);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(TextField).first)).brightness,
        Brightness.light,
      );
      final buyer = auth.currentUser!;
      final request = requests.requestsFor(buyer.id).first;
      final conversation = messages.startConversation(
        recipientId: listing.fishermanId,
      );
      expect(
        messages.sendMessage(
          conversationId: conversation.id,
          text: 'Can I collect this afternoon?',
        ),
        isNull,
      );
      expect(
        orders.submitOrder(buyer: buyer, listingId: listing.id, quantityKg: 1),
        isNull,
      );
      auth.logout();
      await tester.pumpAndSettle();
      expect(landing, findsOneWidget);
      expect(
        auth.login(identifier: '09123456789', password: 'FishCon123'),
        isNull,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bangus').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_right).last);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
      await tester.tap(find.text('My Records').first);
      await tester.pumpAndSettle();
      expect(find.text('Recent Records'), findsOneWidget);
      await tester.tap(find.text('View All'));
      await tester.pumpAndSettle();
      expect(find.text('All Catch Posts'), findsOneWidget);
      expect(find.text('8 kg remaining'), findsOneWidget);
      await tester.tap(find.text(auth.currentUser!.fullName).first);
      await tester.pumpAndSettle();
      expect(find.text('Contact Information'), findsOneWidget);
      await tester.ensureVisible(find.text('Bangus').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bangus').first);
      await tester.pumpAndSettle();
      expect(find.text('Catch Details'), findsOneWidget);
      await tester.tap(find.text('Back').first);
      await tester.pumpAndSettle();
      expect(find.text('All Catch Posts'), findsOneWidget);
      await tester.tap(find.text(auth.currentUser!.fullName).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View in My Records'));
      await tester.tap(find.text('View in My Records'));
      await tester.pumpAndSettle();
      expect(find.text('All Catch Posts'), findsOneWidget);
      await tester.tap(find.text('Buyers'));
      await tester.pumpAndSettle();
      final fisherman = auth.currentUser!;
      final order = orders.ordersForFisherman(fisherman.id).single;
      Future<void> open(String label) async {
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
      }

      await open('Order Requests');
      await tester.tap(find.text('Settings').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        tester
            .widgetList<WorkspaceHeader>(find.byType(WorkspaceHeader))
            .map((w) => w.title),
        contains('Settings'),
      );
      await tester.pumpAndSettle();
      await open('Order Requests');
      await open('View Order');
      expect(find.text('Participants'), findsOneWidget);
      await open('Messages');
      await open('Unread (1)');
      await open(buyer.fullName);
      expect(find.text('Write a message'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField).last,
        'Yes, at the landing.',
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send_outlined));
      await tester.pumpAndSettle();
      expect(
        messages.messagesFor(conversation.id).last.text,
        'Yes, at the landing.',
      );
      await open('Notifications');
      await open('Orders');
      expect(find.text('Today'), findsOneWidget);
      await open('Mark all as read');
      expect(find.text('Unread (0)'), findsOneWidget);
      expect(
        orders.acceptOrder(fisherman: fisherman, orderId: order.id),
        isNull,
      );
      const type = CommentPostType.buyerRequest;
      expect(
        comments.addComment(
          author: fisherman,
          postType: type,
          postId: request.id,
          text: 'Available today',
          attachedCatchId: listing.id,
        ),
        isNull,
      );
      auth.logout();
      await tester.pumpAndSettle();
      auth.login(identifier: '09123456790', password: 'FishCon123');
      await tester.pumpAndSettle();
      await open('My Orders');
      await open('View Order');
      expect(
        Theme.of(tester.element(find.text('Participants'))).brightness,
        Brightness.light,
      );
      await open('Messages');
      await open(fisherman.fullName);
      expect(find.text('Write a message'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'Draft pickup time');
      tester.view.physicalSize = const Size(980, 800);
      await tester.pumpAndSettle();
      expect(find.text('Draft pickup time'), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);
      tester.view.physicalSize = const Size(1360, 900);
      await tester.pumpAndSettle();
      expect(find.text('Draft pickup time'), findsOneWidget);
      await open('Notifications');
      expect(find.text('Today'), findsOneWidget);
      final offer = comments
          .commentsFor(postType: type, postId: request.id)
          .single;
      expect(
        comments.addComment(
          author: auth.currentUser!,
          postType: type,
          postId: request.id,
          text: 'Thank you',
          parentCommentId: offer.id,
        ),
        isNull,
      );
      expect(comments.repliesTo(offer.id), hasLength(1));
      await tester.pumpWidget(const SizedBox());
    },
  );
}
