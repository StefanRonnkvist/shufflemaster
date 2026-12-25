import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shufflemaster/app/app_metadata.dart';
import 'package:shufflemaster/app/home_tabs_page.dart';
import 'package:shufflemaster/shared/widgets/privacy_policy_tab.dart';

void main() {
  Future<void> pumpHomeTabs(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeTabsPage(
          selectedCardBackIndex: 0,
          onCardBackSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.clearAllTestValues();
  });

  group('Privacy Policy', () {
    test('policy text carries all sections', () {
      expect(privacyPolicySections.map((section) => section.$1).toList(), [
        'Information Collection',
        'Data Storage',
        'Third-Party Services',
        'Warranty Disclaimer',
        'Policy Changes',
      ]);
    });

    testWidgets('top-bar button opens the dialog with app metadata', (
      tester,
    ) async {
      await pumpHomeTabs(tester);

      expect(find.byTooltip('Privacy Policy'), findsOneWidget);
      await tester.tap(find.byTooltip('Privacy Policy'));
      await tester.pumpAndSettle();

      expect(find.byType(PrivacyPolicyPage), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('App information'), findsOneWidget);
      expect(find.text('Information Collection'), findsOneWidget);
      expect(find.text('Policy Changes'), findsOneWidget);
      expect(find.textContaining('app-data list'), findsOneWidget);
      expect(find.text('Programmer'), findsOneWidget);
      expect(find.text(appDeveloper), findsOneWidget);
      expect(find.text('Package name'), findsOneWidget);
      expect(find.text(appPackageName), findsOneWidget);
      expect(find.text('Version'), findsOneWidget);
      expect(find.text(appVersion), findsOneWidget);
      expect(find.text('Date updated'), findsOneWidget);
      expect(find.text(resolveBuildDate()), findsOneWidget);

      await tester.tap(find.byTooltip('Close and return to the app'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Close and return to the app'), findsNothing);
      expect(find.byType(PrivacyPolicyPage), findsNothing);
      expect(find.byTooltip('Privacy Policy'), findsOneWidget);
    });

    testWidgets(
      'opening and closing the policy leaves the selected tab alone',
      (tester) async {
        await pumpHomeTabs(tester);

        TabController controller() => DefaultTabController.of(
          tester.element(find.byType(TabBarView)),
        );
        expect(controller().index, 0);

        await tester.tap(find.byTooltip('Privacy Policy'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Close and return to the app'));
        await tester.pumpAndSettle();

        expect(controller().index, 0);
        expect(find.byType(PrivacyPolicyPage), findsNothing);
      },
    );
  });
}
