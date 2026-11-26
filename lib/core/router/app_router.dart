import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/analysis/ingredient_analyzer.dart';
import '../../data/content/additive_library.dart';
import '../../data/models/product.dart';
import '../../features/explore/additive_detail_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/premium/premium_screen.dart';
import '../../features/profile/preferences_screen.dart';
import '../../features/result/label_result_screen.dart';
import '../../features/result/result_screen.dart';
import '../../features/saved/saved_screen.dart';
import '../../features/scan/analyzing_screen.dart';
import '../../features/scan/barcode_scanner_screen.dart';
import '../../features/scan/ingredient_capture_screen.dart';
import '../../features/scan/scan_home_screen.dart';
import '../../features/scan/search_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../state/providers.dart';

/// Location constants so navigation calls never use raw strings.
abstract final class Routes {
  static const onboarding = '/onboarding';
  static const scan = '/scan';
  static const history = '/history';
  static const favorites = '/favorites';
  static const profile = '/profile';
  static const premium = '/premium';
  static const scanner = '/scanner';
  static const ingredientCapture = '/ingredient-capture';
  static const analyzing = '/analyzing';
  static const product = '/product';
  static const labelResult = '/label-result';
  static const search = '/search';
  static const additive = '/additive';

  static String productFor(String barcode) => '$product/$barcode';

  static String analyzingFor(String barcode) => '$analyzing/$barcode';

  static String additiveFor(String code) => '$additive/$code';
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(
    preferencesProvider.select((p) => p.onboardingComplete),
    (_, _) => refresh.value++,
  );
  ref.listen(
    preferencesProvider.select((p) => p.premiumUnlocked),
    (_, _) => refresh.value++,
  );
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.scan,
    refreshListenable: refresh,
    redirect: (context, state) {
      final done = ref.read(preferencesProvider).onboardingComplete;
      final premium = ref.read(preferencesProvider).premiumUnlocked;
      final atOnboarding = state.matchedLocation == Routes.onboarding;
      final atPremium = state.matchedLocation == Routes.premium;
      final dismissedPaywall =
          state.matchedLocation == Routes.scan &&
          state.uri.queryParameters['paywallDismissed'] == '1';
      if (!done && !atOnboarding) return Routes.onboarding;
      if (done && !premium && !atPremium && !dismissedPaywall) {
        return Routes.premium;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: Routes.premium,
        builder: (context, state) => const PremiumScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.scan,
                builder: (context, state) => const ScanHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.history,
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.favorites,
                builder: (context, state) => const SavedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) => const PreferencesScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.scanner,
        builder: (context, state) => const BarcodeScannerScreen(),
      ),
      GoRoute(
        path: Routes.ingredientCapture,
        builder: (context, state) => const IngredientCaptureScreen(),
      ),
      GoRoute(
        path: '${Routes.analyzing}/:barcode',
        builder: (context, state) =>
            AnalyzingScreen(barcode: state.pathParameters['barcode']!),
      ),
      GoRoute(
        path: '${Routes.product}/:barcode',
        builder: (context, state) => ResultScreen(
          barcode: state.pathParameters['barcode']!,
          initialProduct: state.extra is Product
              ? state.extra as Product
              : null,
        ),
      ),
      GoRoute(
        path: Routes.labelResult,
        builder: (context, state) =>
            LabelResultScreen(analysis: state.extra as LabelAnalysis),
      ),
      GoRoute(
        path: Routes.search,
        builder: (context, state) =>
            SearchScreen(initialQuery: state.uri.queryParameters['q']),
      ),
      GoRoute(
        path: '${Routes.additive}/:code',
        builder: (context, state) {
          final extra = state.extra;
          final additive = extra is Additive
              ? extra
              : AdditiveLibrary.byCode(state.pathParameters['code']!);
          return AdditiveDetailScreen(
            code: state.pathParameters['code']!,
            additive: additive,
          );
        },
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
