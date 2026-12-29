import 'package:flutter_test/flutter_test.dart';
import 'package:moviq/app.dart';
import 'package:moviq/core/di/injection_container.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const MoviqApp());
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    await sl.reset();
    await configureDependencies();
  });

  testWidgets('onboarding shows the brand and entry actions', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Moviq'), findsOneWidget);
    expect(find.text('A Simpler Way To\nGet Things Moving'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Connect Account'), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
  });

  testWidgets('guest can explore the home dashboard', (tester) async {
    await _pumpApp(tester);

    await _tapVisible(tester, find.text('Log In'));
    expect(find.text('Welcome back'), findsOneWidget);

    await _tapVisible(tester, find.text('Explore as guest'));

    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Lagos, Nigeria'), findsOneWidget);
    expect(find.text('Active shipments'), findsOneWidget);
    expect(find.text('MVQ-9W3E6F'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Chats'), findsOneWidget);
  });

  testWidgets('demo account can log in, browse orders and filter', (
    tester,
  ) async {
    await _pumpApp(tester);

    await _tapVisible(tester, find.text('Log In'));
    await _tapVisible(tester, find.text('Autofill'));
    await _tapVisible(tester, find.text('Log In'));

    expect(find.text('Quick actions'), findsOneWidget);

    await _tapVisible(tester, find.text('Orders'));
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('MVQ-9W3E6F'), findsOneWidget);

    await _tapVisible(tester, find.text('Delivered'));
    expect(find.text('MVQ-1P8R5D'), findsOneWidget);
    expect(find.text('MVQ-9W3E6F'), findsNothing);
  });

  testWidgets('user can open a shipment and see its tracking history', (
    tester,
  ) async {
    await _pumpApp(tester);

    await _tapVisible(tester, find.text('Log In'));
    await _tapVisible(tester, find.text('Explore as guest'));

    await _tapVisible(tester, find.text('Orders'));
    await _tapVisible(tester, find.text('MVQ-9W3E6F'));

    expect(find.text('Shipment details'), findsOneWidget);
    expect(find.text('Tracking history'), findsOneWidget);
    expect(find.text('Aisha Bello'), findsAtLeastNWidgets(1));
    expect(find.text('Cancel shipment'), findsOneWidget);
  });
}
