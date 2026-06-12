import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/routes/auth_guard.dart';
import 'package:aove360/ui/main/app_main_shell_provider.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_data.dart';
import '../helpers/widget_harness.dart';

void main() {
  group('Navigation widgets', () {
    testWidgets('client bottom nav exposes only client tabs and handles taps', (
      tester,
    ) async {
      final selected = <AppNavItem>[];

      await tester.pumpWidget(
        testApp(
          child: Scaffold(
            bottomNavigationBar: AppBottomNavBar.client(
              currentItem: AppNavItem.home,
              onItemSelected: selected.add,
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Inicio'), findsOneWidget);
      expect(find.bySemanticsLabel('Tienda'), findsOneWidget);
      expect(find.bySemanticsLabel('Chatbot'), findsOneWidget);
      expect(find.bySemanticsLabel('Academia'), findsOneWidget);
      expect(find.bySemanticsLabel('Perfil'), findsOneWidget);
      expect(find.bySemanticsLabel('Dashboard'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Tienda'));

      expect(selected, [AppNavItem.shop]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('admin bottom nav is overflow-free on narrow screens', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        testApp(
          surfaceSize: const Size(320, 640),
          child: Scaffold(
            bottomNavigationBar: AppBottomNavBar.admin(
              currentItem: AppNavItem.dashboard,
              onItemSelected: (_) {},
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Dashboard'), findsOneWidget);
      expect(find.bySemanticsLabel('Chatbot'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shell provider changes tab idempotently', (tester) async {
      final provider = AppMainShellProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      provider.setCurrentItem(AppNavItem.shop);
      provider.setCurrentItem(AppNavItem.shop);
      provider.setCurrentItem(AppNavItem.academy);

      expect(provider.currentItem, AppNavItem.academy);
      expect(notifications, 2);
    });
  });

  group('AuthGuard', () {
    testWidgets('renders protected child when session resolves with profile', (
      tester,
    ) async {
      final sessionProvider = SessionProvider(
        repository: FakeSessionRepository(
          profileResult: BaseResultSuccess(profile()),
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: sessionProvider,
          child: testApp(
            child: AuthGuard(
              redirectRouteName: '/login',
              builder: (_) => const Text('protected'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('protected'), findsOneWidget);
    });

    testWidgets('redirects to login when session has no profile', (
      tester,
    ) async {
      final sessionProvider = SessionProvider(
        repository: FakeSessionRepository(
          profileResult: const BaseResultSuccess(null),
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: sessionProvider,
          child: testApp(
            routes: {'/login': (_) => const Scaffold(body: Text('login page'))},
            child: AuthGuard(
              redirectRouteName: '/login',
              builder: (_) => const Text('protected'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('login page'), findsOneWidget);
      expect(find.text('protected'), findsNothing);
    });
  });
}
