import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart' as mobile;
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/screens/auth/auth_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Small screen discovery, paused slides and theme changes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'fishcon.light': true});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    mobile.main();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pause slideshow'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play slideshow'), findsOneWidget);
    await tester.ensureVisible(find.text('Discover FishCon'));
    await tester.tap(find.text('Discover FishCon'));
    await tester.pumpAndSettle();
    expect(find.text('From catch to pickup'), findsOneWidget);
    await tester.tap(find.text('Get Started').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buyer'));
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Your name'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final role in ['Fisherman', 'Buyer']) {
    testWidgets('Phone registration and theme handoff for $role', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      mobile.main();
      await tester.pumpAndSettle();
      final auth = tester.element(find.byType(AuthScreen)).read<AuthProvider>();
      Future<void> press(String label) async {
        final f = find.text(label).first;
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      Future<void> enter(int i, String value) =>
          tester.enterText(find.byType(TextFormField).at(i), value);
      await tester.tap(find.byTooltip('Switch to light mode'));
      await tester.pumpAndSettle();
      await press('Log In');
      await press('Forgot password?');
      await press('Preview recovery');
      expect(find.textContaining('Enter a valid mobile'), findsOneWidget);
      await enter(0, '09180000001');
      await press('Preview recovery');
      expect(find.text('Recovery preview'), findsOneWidget);
      await press('Back to login');
      await press('Create an account');
      await press('Next');
      expect(find.textContaining('Choose Fisherman or Buyer'), findsOneWidget);
      await press(role);
      await press('Next');
      await enter(0, 'Ana');
      await enter(1, 'Santos');
      await press('Next');
      await press('Back');
      expect(find.text('Ana'), findsOneWidget);
      await press('Next');
      await enter(0, 'Cabadbaran City');
      await enter(1, 'Barangay 9');
      await press('Next');
      await enter(0, '09180000001');
      await enter(1, 'Example123');
      await enter(2, 'Example123');
      await press('Create Account');
      await press('Go to Login');
      expect(find.text('09180000001'), findsOneWidget);
      await enter(1, 'Example123');
      await press('Log In');
      expect(auth.currentUser!.role.label, role);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.light,
      );
      auth.logout();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
