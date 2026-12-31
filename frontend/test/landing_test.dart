import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/landing_features.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets(
    'Registration validates each step and preserves details on Back',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(980, 850);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MyApp());
      Future<void> press(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> next() => press(find.text('Next'));
      Finder field(int i) => find.byType(TextFormField).at(i);
      await press(find.text('Get Started').first);
      await next();
      expect(find.text('Choose your role.'), findsOneWidget);
      await press(find.text('Buyer'));
      await tester.enterText(field(0), 'Ana');
      await tester.enterText(field(1), 'Santos');
      await next();
      expect(find.text('Personal details'), findsOneWidget);
      await press(find.text('Back'));
      expect(find.text('Ana'), findsOneWidget);
      await next();
      await next();
      expect(find.text('Select your birthdate.'), findsOneWidget);
      await press(field(2));
      await press(find.text('OK'));
      await next();
      expect(find.text('Step 3 of 4'), findsOneWidget);
      await tester.enterText(field(0), 'Cabadbaran City');
      await tester.enterText(field(1), 'Barangay 9');
      await next();
      await tester.enterText(field(0), '09187654321');
      await tester.enterText(field(2), 'Example123');
      await tester.enterText(field(3), 'Example123');
      await press(find.text('Create Account'));
      expect(find.text('Account created. Log in to continue.'), findsOneWidget);
      expect(find.text('09187654321'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Landing appearance follows the switch into the login dialog', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
    await tester.tap(find.text('Log In').first);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Welcome back'))).brightness,
      Brightness.light,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('The preview carries the reservation quantity into chat', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: LandingFeatures())),
      ),
    );
    await tester.tap(find.text('Reservation requests'));
    await tester.pumpAndSettle();
    final plus = find.byTooltip('Add one kilogram');
    await tester.ensureVisible(plus);
    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(find.text('3 kg'), findsOneWidget);
    final chat = find.text('Direct conversations');
    await tester.ensureVisible(chat);
    await tester.tap(chat);
    await tester.pumpAndSettle();
    expect(find.textContaining('pick up 3 kg'), findsOneWidget);
  });
  testWidgets('Recovery preview validates input and returns to login', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    Future<void> press(String label) async {
      final control = find.text(label).first;
      await tester.ensureVisible(control);
      await tester.tap(control);
      await tester.pumpAndSettle();
    }

    await press('Log In');
    await press('Forgot password?');
    await press('Preview recovery');
    expect(
      find.text('Enter your email address or contact number.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).first, '09123456789');
    await press('Preview recovery');
    expect(find.textContaining('No SMS was sent'), findsOneWidget);
    await press('Back to login');
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
