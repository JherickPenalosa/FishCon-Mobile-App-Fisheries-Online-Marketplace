import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/screens/landing_screen.dart';
import 'package:mobile/providers/buyer_requests_provider.dart';
import 'package:mobile/providers/catches_provider.dart';
import 'package:mobile/providers/orders_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'Publish a catch and request, validate stock and submit checkout',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1360, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MyApp());
      final landing = find.byType(LandingScreen);
      final auth = tester.widget<LandingScreen>(landing).authProvider;
      final context = tester.element(landing);
      final catches = context.read<CatchesProvider>();
      final requests = context.read<BuyerRequestsProvider>();
      final orders = context.read<OrdersProvider>();
      Future<void> tap(String text) async {
        final button = find.text(text).first;
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      Future<void> field(String label, String value) async {
        final target = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.labelText == label,
        );
        await tester.ensureVisible(target);
        await tester.enterText(target, value);
        await tester.pumpAndSettle();
      }

      expect(
        auth.login(identifier: '09123456789', password: 'FishCon123'),
        isNull,
      );
      await tester.pumpAndSettle();
      await tap('Add New Catch');
      await field('Total quantity (kg)', '5');
      await tap('Messages');
      await tap('Keep Editing');
      expect(find.text('5'), findsOneWidget);
      await tap('Settings');
      await tap('Discard Changes');
      expect(find.text('Light workspace'), findsOneWidget);
      await tap('Add New Catch');
      await field('Total quantity (kg)', '5');
      await field('Price per kg (₱)', '120.50');
      await field('Pickup / landing location', 'Cabadbaran landing');
      expect(find.text('₱602.50'), findsOneWidget);
      tester.view.physicalSize = const Size(390, 740);
      await tester.pumpAndSettle();
      await tap('Publish Catch');
      expect(find.text('This field is required.'), findsOneWidget);
      await field('Fish name / type', 'Tamban');
      await tap('Publish Catch');
      expect(
        catches
            .listingsFor(auth.currentUser!.id)
            .where((l) => l.fishName == 'Tamban'),
        hasLength(1),
      );
      auth.logout();
      tester.view.physicalSize = const Size(1360, 900);
      await tester.pumpAndSettle();
      expect(
        auth.login(identifier: '09123456790', password: 'FishCon123'),
        isNull,
      );
      await tester.pumpAndSettle();
      final buyer = auth.currentUser!;
      await tap('My Requests');
      await tap('Create Buyer Request');
      await field('Fish wanted', 'Tamban');
      await field('Quantity needed (kg)', '2.5');
      await field('Budget per kg (₱, optional)', '125');
      expect(find.text('₱312.50'), findsOneWidget);
      await field('Request details', 'Pickup this afternoon');
      await tap('Publish Request');
      expect(
        requests.requestsFor(buyer.id).where((r) => r.fishName == 'Tamban'),
        hasLength(1),
      );
      await tap('Marketplace');
      await tap('Tamban');
      await tap('Order Now');
      await field('Quantity to order (kg)', '6');
      expect(find.text('Only 5 kg is available.'), findsOneWidget);
      await tap('Submit Order Request');
      expect(orders.ordersForBuyer(buyer.id), isEmpty);
      await field('Quantity to order (kg)', '2.5');
      expect(find.text('₱301.25'), findsOneWidget);
      await tap('Submit Order Request');
      await tap('Done');
      expect(orders.ordersForBuyer(buyer.id).single.totalAmount, 301.25);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
