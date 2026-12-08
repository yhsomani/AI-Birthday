import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_birthday/app/providers.dart';
import 'package:ai_birthday/core/security/credential_storage.dart';
import 'package:ai_birthday/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  group('OnboardingScreen Flow & Truthfulness', () {
    late InMemoryCredentialStorage fakeStorage;
    late GoRouter testRouter;

    setUp(() {
      fakeStorage = InMemoryCredentialStorage();
      testRouter = GoRouter(
        initialLocation: '/onboarding',
        routes: [
          GoRoute(
            path: '/onboarding',
            builder: (context, state) => const OnboardingScreen(),
          ),
          GoRoute(
            path: '/dashboard',
            builder: (context, state) =>
                const Scaffold(body: Text('Dashboard Screen')),
          ),
          GoRoute(
            path: '/people/add',
            builder: (context, state) =>
                const Scaffold(body: Text('Add Person Screen')),
          ),
          GoRoute(
            path: '/people',
            builder: (context, state) =>
                const Scaffold(body: Text('People Screen')),
          ),
        ],
      );
    });

    Widget buildTestApp() {
      return ProviderScope(
        overrides: [credentialStorageProvider.overrideWithValue(fakeStorage)],
        child: MaterialApp.router(routerConfig: testRouter),
      );
    }

    testWidgets('displays page 1 with core 5-step loop and privacy guarantee', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Never miss a birthday that matters.'), findsOneWidget);
      expect(
        find.text('Remember → Prepare → Personalize → Review → Send'),
        findsOneWidget,
      );
      expect(find.text('Device readiness'), findsOneWidget);
      expect(find.text('Private by default'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });

    testWidgets('navigates through pages to completion and saves status', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Page 1 -> Page 2
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Bring in your birthdays'), findsOneWidget);
      expect(find.text('Add Birthday Manually'), findsOneWidget);
      expect(find.text('Open Phone Contact Import'), findsOneWidget);
      expect(
        find.textContaining('asks for contacts permission'),
        findsOneWidget,
      );

      // Page 2 -> Page 3
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Prepared ahead of time'), findsOneWidget);
      expect(find.text('7 Days'), findsOneWidget);
      expect(find.text('2 Days'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(
        find.textContaining(
          'Reminders are optional and start only after you enable them',
        ),
        findsOneWidget,
      );
      expect(find.text('Get Started'), findsOneWidget);

      // Tap Get Started -> Saves onboarding completion and goes to dashboard
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(await fakeStorage.hasCompletedOnboarding(), isTrue);
      expect(find.text('Dashboard Screen'), findsOneWidget);
    });

    testWidgets('tapping Skip finishes onboarding and navigates to dashboard', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(await fakeStorage.hasCompletedOnboarding(), isTrue);
      expect(find.text('Dashboard Screen'), findsOneWidget);
    });

    testWidgets('reports onboarding storage failure without navigating', (
      tester,
    ) async {
      final failingStorage = _FailingCompletionStorage();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            credentialStorageProvider.overrideWithValue(failingStorage),
          ],
          child: MaterialApp.router(routerConfig: testRouter),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not save your progress. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Dashboard Screen'), findsNothing);
    });

    testWidgets(
      'Add Birthday Manually completes onboarding and keeps the form open',
      (tester) async {
        // Regression for the push-then-pop race: _finishOnboarding's pop()
        // used to land after the push and dismiss the just-opened form.
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Add Birthday Manually'));
        await tester.pumpAndSettle();

        expect(await fakeStorage.hasCompletedOnboarding(), isTrue);
        expect(find.text('Add Person Screen'), findsOneWidget);
        expect(find.text('Bring in your birthdays'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Import from Phone Contacts completes onboarding and lands on People',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        final importAction = find.text('Open Phone Contact Import');
        await tester.ensureVisible(importAction);
        await tester.pumpAndSettle();
        await tester.tap(importAction);
        await tester.pumpAndSettle();

        expect(await fakeStorage.hasCompletedOnboarding(), isTrue);
        expect(find.text('People Screen'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('page indicator dots expose Step N of 3 semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Step 1 of 3'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Step 2 of 3'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Step 3 of 3'), findsOneWidget);
      handle.dispose();
    });

    testWidgets(
      'persistent storage failure offers Continue anyway bypass without trapping',
      (tester) async {
        final failingStorage = _FailingCompletionStorage();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              credentialStorageProvider.overrideWithValue(failingStorage),
            ],
            child: MaterialApp.router(routerConfig: testRouter),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        expect(find.text('Continue anyway'), findsOneWidget);
        await tester.tap(find.text('Continue anyway'));
        await tester.pumpAndSettle();

        expect(find.text('Dashboard Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'renders all 3 pages cleanly at 320dp 2.0x and desktop widths',
      (tester) async {
        for (final (size, scale) in const [
          (Size(320, 740), 2.0),
          (Size(360, 740), 2.0),
          (Size(1280, 800), 1.0),
        ]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final router = GoRouter(
            initialLocation: '/onboarding',
            routes: [
              GoRoute(
                path: '/onboarding',
                builder: (context, state) =>
                    OnboardingScreen(key: ValueKey(size)),
              ),
              GoRoute(
                path: '/dashboard',
                builder: (context, state) =>
                    const Scaffold(body: Text('Dashboard Screen')),
              ),
            ],
          );
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                credentialStorageProvider.overrideWithValue(fakeStorage),
              ],
              child: MaterialApp.router(routerConfig: router),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets('replay mode exits even when storage write fails', (
      tester,
    ) async {
      final failingStorage = _FailingCompletionStorage();
      final replayRouter = GoRouter(
        initialLocation: '/onboarding?replay=true',
        routes: [
          GoRoute(
            path: '/onboarding',
            builder: (context, state) => OnboardingScreen(
              isReplay: state.uri.queryParameters['replay'] == 'true',
            ),
          ),
          GoRoute(
            path: '/dashboard',
            builder: (context, state) =>
                const Scaffold(body: Text('Dashboard Screen')),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            credentialStorageProvider.overrideWithValue(failingStorage),
          ],
          child: MaterialApp.router(routerConfig: replayRouter),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Screen'), findsOneWidget);
    });
  });
}

class _FailingCompletionStorage extends InMemoryCredentialStorage {
  @override
  Future<void> setCompletedOnboarding(bool completed) async {
    throw StateError('Storage unavailable');
  }
}
