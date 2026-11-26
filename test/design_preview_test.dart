import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:halal_lens/data/local/local_store.dart';
import 'package:halal_lens/core/theme/app_theme.dart';
import 'package:halal_lens/data/models/halal_info.dart';
import 'package:halal_lens/data/models/halal_status.dart';
import 'package:halal_lens/data/models/product.dart';
import 'package:halal_lens/features/result/result_screen.dart';
import 'package:halal_lens/main.dart';
import 'package:halal_lens/state/providers.dart';

Future<void> _pumpPreview(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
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

void main() {
  testWidgets('welcome design preview', (tester) async {
    await _pumpPreview(tester);
    await expectLater(
      find.byType(Scaffold).first,
      matchesGoldenFile('design_previews/welcome.png'),
    );
  }, tags: const ['golden']);

  testWidgets('scan home design preview', (tester) async {
    await _pumpPreview(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold).first,
      matchesGoldenFile('design_previews/scan_home.png'),
    );
  }, tags: const ['golden']);

  testWidgets('result design preview', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    const product = Product(
      barcode: '8901234567890',
      name: 'Classic Milk Chocolate',
      brand: 'Example Foods',
      quantity: '100 g',
      status: HalalStatus.halal,
      ingredientsText:
          'Sugar, cocoa butter, milk powder, cocoa mass, emulsifier.',
      halal: HalalInfo(
        status: HalalStatus.halal,
        summary: 'No pork or alcohol found in the listed ingredients.',
        reasons: [
          HalalReason(
            type: 'ingredients-ok',
            text: 'No pork or alcohol was found in the ingredient list.',
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(store)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const ResultScreen(
            barcode: '8901234567890',
            initialProduct: product,
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byType(Scaffold).first,
      matchesGoldenFile('design_previews/result.png'),
    );
  }, tags: const ['golden']);
}
