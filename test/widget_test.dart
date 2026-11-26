import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:halal_lens/data/local/local_store.dart';
import 'package:halal_lens/main.dart';
import 'package:halal_lens/state/providers.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final store = await LocalStore.open();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [localStoreProvider.overrideWithValue(store)],
      child: const HalalLensApp(),
    ),
  );
  await tester.pump();
}

Future<void> _finishOnboarding(WidgetTester tester) async {
  for (final label in ['Get started', 'Continue', 'See membership']) {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byTooltip('Maybe later'));
  await tester.pumpAndSettle();
}

Future<void> _unlockForTest(WidgetTester tester) async {
  final context = tester.element(find.byType(HalalLensApp));
  final container = ProviderScope.containerOf(context);
  await container.read(preferencesProvider.notifier).setPremiumUnlocked(true);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch shows the welcome screen', (tester) async {
    await _pumpApp(tester);

    expect(find.text('HALAL LENS'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('scan access is gated until premium is unlocked', (tester) async {
    await _pumpApp(tester);
    await _finishOnboarding(tester);

    expect(find.text('Scan product'), findsOneWidget);
    await tester.tap(find.text('Scan product'));
    await tester.pumpAndSettle();
    expect(find.text('Shop with confidence.'), findsOneWidget);
  });

  testWidgets('completing onboarding opens the scan home', (tester) async {
    await _pumpApp(tester);
    await _unlockForTest(tester);

    await _finishOnboarding(tester);

    expect(find.text('Scan product'), findsOneWidget);
    expect(find.text('What’s\ninside?'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('bottom navigation reaches every tab', (tester) async {
    await _pumpApp(tester);
    await _unlockForTest(tester);

    await _finishOnboarding(tester);

    await tester.tap(find.text('History'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your scans'), findsOneWidget);

    await tester.tap(find.text('Favorites'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('No favorites yet'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your app'), findsOneWidget);
  });

  testWidgets('core flow remains usable on a small landscape phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(667, 375);
    tester.view.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);

    await _pumpApp(tester);
    await _unlockForTest(tester);
    expect(find.text('Get started'), findsOneWidget);

    await _finishOnboarding(tester);

    expect(find.text('Scan product'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
