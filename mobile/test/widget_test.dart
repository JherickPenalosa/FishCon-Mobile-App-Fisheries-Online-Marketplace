import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart' as mobile;
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/providers/catches_provider.dart';
import 'package:mobile/screens/auth/auth_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Mobile boots with demo accounts and shared listings', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    mobile.main();
    await tester.pumpAndSettle();
    final login = find.byType(AuthScreen);
    final context = tester.element(login);
    final auth = context.read<AuthProvider>();
    final catches = context.read<CatchesProvider>();
    expect(
      auth.login(contactNumber: '09123456789', password: 'Fishcon123'),
      isNull,
    );
    await tester.pumpAndSettle();
    expect(find.text('My Records'), findsOneWidget);
    expect(catches.listingsFor(auth.currentUser!.id), isNotEmpty);
    auth.logout();
    await tester.pumpAndSettle();
    expect(login, findsOneWidget);
    expect(tester.element(login).read<CatchesProvider>(), same(catches));
    await tester.pumpWidget(const SizedBox());
  });
}
