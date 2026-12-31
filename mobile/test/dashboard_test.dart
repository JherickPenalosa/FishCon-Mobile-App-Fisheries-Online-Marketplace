import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart' as mobile;
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/screens/auth/auth_screen.dart';
import 'package:mobile/widgets/harbor_banner.dart';
import 'package:mobile/widgets/record_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Profile drafts, validation and session password changes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    mobile.main();
    await tester.pumpAndSettle();
    final auth = tester.element(find.byType(AuthScreen)).read<AuthProvider>();
    const number = '09123456789';
    expect(auth.login(contactNumber: number, password: 'Fishcon123'), isNull);
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(target.first);
      await tester.pumpAndSettle();
      await tester.tap(target.first);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Profile'));
    await tap(find.text('Edit Profile'));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, '');
    await tap(find.text('Save Changes'));
    expect(find.text('This field is required.'), findsOneWidget);
    await tester.enterText(fields.first, 'Draft');
    await tap(find.byTooltip('Back'));
    await tap(find.text('Keep Editing'));
    expect(find.text('Draft'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    await tap(find.text('Discard Changes'));
    expect(auth.currentUser!.firstName, isNot('Draft'));
    await tap(find.text('Change Password'));
    await tester.enterText(fields.at(0), 'incorrect');
    await tester.enterText(fields.at(1), 'DemoPassword9');
    await tester.enterText(fields.at(2), 'DemoPassword9');
    await tap(find.text('Update password'));
    expect(find.text('Your current password is incorrect.'), findsOneWidget);
    await tester.enterText(fields.first, 'Fishcon123');
    await tap(find.text('Update password'));
    expect(find.text('Activity Summary'), findsOneWidget);
    auth.logout();
    expect(
      auth.login(contactNumber: number, password: 'Fishcon123'),
      isNotNull,
    );
    expect(
      auth.login(contactNumber: number, password: 'DemoPassword9'),
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Narrow buyer dashboard shows purchases and buyer activity', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'fishcon.light': true});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    mobile.main();
    await tester.pumpAndSettle();
    final auth = tester.element(find.byType(AuthScreen)).read<AuthProvider>();
    expect(
      auth.login(contactNumber: '09987654321', password: 'Fishcon123'),
      isNull,
    );
    await tester.pumpAndSettle();
    Future<void> tab(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> open(Finder target) async {
      if (target.evaluate().isEmpty) {
        await tester.dragUntilVisible(
          target,
          find.byType(ListView).first,
          const Offset(0, -260),
          maxIteration: 8,
        );
      }
      await tester.ensureVisible(target.first);
      await tester.pumpAndSettle();
      await tester.tap(target.first);
      await tester.pumpAndSettle();
    }

    await open(find.text('Bangus'));
    await open(find.text('Questions and Replies'));
    await tester.enterText(
      find.byType(TextFormField).last,
      'Can I collect today?',
    );
    await open(find.text('Send Comment'));
    expect(find.text('Can I collect today?'), findsOneWidget);
    await open(find.text('Reply').last);
    await tester.enterText(find.byType(TextFormField).last, 'Around noon?');
    await open(find.text('Send Reply'));
    expect(find.text('Around noon?'), findsOneWidget);
    await open(find.byTooltip('Back'));
    await open(find.text('Order Now'));
    expect(find.text('Your order'), findsOneWidget);
    await open(find.byTooltip('Back'));
    await open(find.text('Message Fisherman'));
    await tester.enterText(
      find.byType(TextField).first,
      'Is pickup at noon possible?',
    );
    await tester.pump();
    await open(find.byTooltip('Send message'));
    expect(find.byIcon(Icons.done), findsWidgets);
    await open(find.byTooltip('Back'));
    await open(find.byTooltip('Back'));
    await tab('My Orders');
    expect(find.text('Track your purchases'), findsOneWidget);
    await tab('Profile');
    expect(find.text('Orders placed'), findsOneWidget);
    expect(find.text('View in My Records'), findsNothing);
    await open(find.text('My Buyer Requests'));
    await open(find.text('Create Buyer Request'));
    expect(find.text('What do you need?'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Phone dashboard links profile records, filters and settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 820);
    addTearDown(tester.view.reset);
    mobile.main();
    await tester.pumpAndSettle();
    final auth = tester.element(find.byType(AuthScreen)).read<AuthProvider>();
    expect(
      auth.login(contactNumber: '09123456789', password: 'Fishcon123'),
      isNull,
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target.first);
      await tester.pumpAndSettle();
      await tester.tap(target.first);
      await tester.pumpAndSettle();
    }

    Future<void> tab(String label) => tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    expect(find.byType(HarborBanner), findsOneWidget);
    await tap(find.byTooltip('Messages'));
    expect(find.text('No conversations yet'), findsOneWidget);
    await tab('Buyers');
    await tap(find.text('Budget listed'));
    await tab('Profile');
    await tap(find.text('View in My Records'));
    expect(find.text('Your catch log'), findsOneWidget);
    await tap(find.byTooltip('Filter records by status'));
    await tap(find.text('Sold out').last);
    expect(find.text('Clear filter'), findsOneWidget);
    await tap(find.text('Clear filter'));
    await tab('Profile');
    await tap(find.byType(RecordCard));
    expect(find.text('Catch Details'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    expect(find.text('Your catch log'), findsOneWidget);
    await tap(find.byTooltip('Settings'));
    await tap(find.text('Light workspace'));
    expect(
      Theme.of(tester.element(find.text('Light workspace'))).brightness,
      Brightness.light,
    );
    await tap(find.byTooltip('Notifications'));
    expect(find.text('Marketplace updates'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
