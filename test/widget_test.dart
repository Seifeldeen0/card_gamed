import 'package:card_gamed/main.dart';
import 'package:card_gamed/providers/auth_provider.dart';
import 'package:card_gamed/providers/cart_provider.dart';
import 'package:card_gamed/providers/search_provider.dart';
import 'package:card_gamed/providers/theme_provider.dart';
import 'package:card_gamed/widgets/brut_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final auth = await AuthProvider.load();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

// The welcome screen has an endless animation, so pumpAndSettle would never
// return. Pump a fixed amount of time instead.
Future<void> settle(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 1));

Future<void> fillAndSubmit(
  WidgetTester tester, {
  required String buttonLabel,
  required List<String> fields,
}) async {
  for (var i = 0; i < fields.length; i++) {
    await tester.enterText(find.byType(TextFormField).at(i), fields[i]);
  }
  await tester.tap(find.widgetWithText(BrutButton, buttonLabel));
  await settle(tester);
  await settle(tester);
}

void main() {
  testWidgets('Welcome screen has a single Log In entry point', (tester) async {
    await pumpApp(tester);

    expect(find.widgetWithText(BrutButton, 'LOG IN'), findsOneWidget);
    expect(find.byType(BrutButton), findsOneWidget);
    expect(find.text('ENTER STORE'), findsNothing);
    expect(find.text('SHOP BRANDS'), findsNothing);
  });

  testWidgets('Log In offers Log In and Create an Account', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.widgetWithText(BrutButton, 'LOG IN'));
    await settle(tester);

    expect(find.widgetWithText(BrutButton, 'LOG IN'), findsNWidgets(2));
    expect(
      find.widgetWithText(BrutButton, 'CREATE AN ACCOUNT'),
      findsOneWidget,
    );
  });

  testWidgets('Sign up, switch account, then log back in', (tester) async {
    await pumpApp(tester);

    // Welcome -> options -> sign up.
    await tester.tap(find.widgetWithText(BrutButton, 'LOG IN'));
    await settle(tester);
    await tester.tap(find.widgetWithText(BrutButton, 'CREATE AN ACCOUNT'));
    await settle(tester);
    await fillAndSubmit(
      tester,
      buttonLabel: 'CREATE ACCOUNT',
      fields: ['Player@Example.com', 'secret1', 'secret1'],
    );
    expect(find.text('SHOP BRANDS'), findsOneWidget);

    // Switch Account returns to Welcome.
    await tester.tap(find.byTooltip('Switch account'));
    await settle(tester);
    await settle(tester);
    expect(find.text('SHOP BRANDS'), findsNothing);
    expect(find.widgetWithText(BrutButton, 'LOG IN'), findsOneWidget);

    // A wrong password is rejected.
    await tester.tap(find.widgetWithText(BrutButton, 'LOG IN'));
    await settle(tester);
    await tester.tap(find.widgetWithText(BrutButton, 'LOG IN').last);
    await settle(tester);
    await fillAndSubmit(
      tester,
      buttonLabel: 'LOG IN',
      fields: ['player@example.com', 'wrong-password'],
    );
    expect(find.text('Incorrect email or password.'), findsOneWidget);
    expect(find.text('SHOP BRANDS'), findsNothing);

    // The right one gets in (email is case-insensitive).
    await fillAndSubmit(
      tester,
      buttonLabel: 'LOG IN',
      fields: ['PLAYER@example.com', 'secret1'],
    );
    expect(find.text('SHOP BRANDS'), findsOneWidget);
  });
}
