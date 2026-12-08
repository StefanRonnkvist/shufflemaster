import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shufflemaster/app/home_tabs_page.dart';
import 'package:shufflemaster/features/privacy/privacy_kit.dart';

void main() {
  setUp(() {
    resetPrivacyVariablesForTesting();
  });

  tearDown(() {
    resetPrivacyVariablesForTesting();
  });

  group('Privacy variables boot capture', () {
    test('default privacy variables match Shuffle Master configuration', () {
      expect(appDeveloper, equals('Stefan Ronnkvist'));
      expect(appDisplayName, equals('Shuffle Master'));
      expect(appPackageName, equals('com.stefanronnkvist.paid.shufflemaster'));
      expect(versionNumber, equals('0.1.34+35'));
      expect(appVersion, equals('0.1.34+35'));
      expect(privacyPolicyEffectiveDate, matches(r'^\d{2}/\d{2}/\d{4}$'));
      expect(appBuildDate, equals(privacyPolicyEffectiveDate));
    });

    test(
      'captureBootVariables captures custom PackageInfo and boot date',
      () async {
        PackageInfo.setMockInitialValues(
          appName: 'Custom App',
          packageName: 'com.custom.cards',
          version: '1.2.3',
          buildNumber: '456',
          buildSignature: '',
        );
        final customBootDate = DateTime(2026, 7, 15);
        await captureBootVariables(bootDate: customBootDate);

        expect(appDeveloper, equals('Stefan Ronnkvist'));
        expect(appDisplayName, equals('Custom App'));
        expect(appPackageName, equals('com.custom.cards'));
        expect(privacyPolicyEffectiveDate, equals('07/15/2026'));
        expect(PrivacyKit.appDeveloper, equals('Stefan Ronnkvist'));
        expect(PrivacyKit.appDisplayName, equals('Custom App'));
        expect(PrivacyKit.appPackageName, equals('com.custom.cards'));
        expect(PrivacyKit.privacyPolicyEffectiveDate, equals('07/15/2026'));
        expect(PrivacyKit.appBuildDate, equals('07/15/2026'));
      },
    );

    test(
      'captureBootVariables with fallback when platform info is empty',
      () async {
        final emptyInfo = PackageInfo(
          appName: '',
          packageName: '',
          version: '',
          buildNumber: '',
        );
        await captureBootVariables(packageInfo: emptyInfo);

        expect(appDeveloper, equals('Stefan Ronnkvist'));
        expect(appDisplayName, equals('Shuffle Master'));
        expect(
          appPackageName,
          equals('com.stefanronnkvist.paid.shufflemaster'),
        );
        expect(versionNumber, equals('0.1.34+35'));
      },
    );

    test('captureBootVariables ensures package name is full when given short or placeholder', () async {
      final shortInfo = PackageInfo(
        appName: 'Shuffle Master',
        packageName: 'shufflemaster',
        version: '0.1.31',
        buildNumber: '32',
      );
      await captureBootVariables(packageInfo: shortInfo);
      expect(appPackageName, equals('com.stefanronnkvist.paid.shufflemaster'));

      final templateInfo = PackageInfo(
        appName: 'Shuffle Master',
        packageName: 'com.example.shufflemaster',
        version: '0.1.31',
        buildNumber: '32',
      );
      await captureBootVariables(packageInfo: templateInfo);
      expect(appPackageName, equals('com.stefanronnkvist.paid.shufflemaster'));
    });

    test('isFullPackageName and resolveFullPackageName validate full package names', () {
      expect(
        isFullPackageName('com.stefanronnkvist.paid.shufflemaster'),
        isTrue,
      );
      expect(isFullPackageName('com.custom.deck'), isTrue);
      expect(isFullPackageName('shufflemaster'), isFalse);
      expect(isFullPackageName('com.example.shufflemaster'), isFalse);
      expect(isFullPackageName(''), isFalse);
      expect(
        resolveFullPackageName('shufflemaster'),
        equals('com.stefanronnkvist.paid.shufflemaster'),
      );
      expect(
        resolveFullPackageName('com.example.shufflemaster'),
        equals('com.stefanronnkvist.paid.shufflemaster'),
      );
      expect(
        resolveFullPackageName('com.custom.deck'),
        equals('com.custom.deck'),
      );
    });

    test('setters allow manual assignment of privacy variables', () {
      appDeveloper = 'Custom Developer';
      appDisplayName = 'Custom App';
      appPackageName = 'com.custom.app';
      versionNumber = '2.0.0';
      privacyPolicyEffectiveDate = '01/01/2027';

      expect(appDeveloper, equals('Custom Developer'));
      expect(appDisplayName, equals('Custom App'));
      expect(appPackageName, equals('com.custom.app'));
      expect(versionNumber, equals('2.0.0'));
      expect(privacyPolicyEffectiveDate, equals('01/01/2027'));
      expect(appBuildDate, equals('01/01/2027'));
    });

    test(
      'postAppData sends captured privacy variables in HTTP payload',
      () async {
        PackageInfo.setMockInitialValues(
          appName: 'Shuffle Master',
          packageName: 'com.stefanronnkvist.paid.shufflemaster',
          version: '0.1.31',
          buildNumber: '32',
          buildSignature: '',
        );
        await captureBootVariables(bootDate: DateTime(2026, 12, 6));

        Map<String, String>? capturedBody;
        final mockClient = MockClient((request) async {
          if (request.url.toString() == appDataEndpoint) {
            capturedBody = request.bodyFields;
            return http.Response('OK', 200);
          }
          return http.Response('Not Found', 404);
        });

        final success = await postAppData(client: mockClient);
        expect(success, isTrue);
        expect(capturedBody, isNotNull);
        expect(capturedBody!['developer'], equals('Stefan Ronnkvist'));
        expect(capturedBody!['appName'], equals('Shuffle Master'));
        expect(
          capturedBody!['packageName'],
          equals('com.stefanronnkvist.paid.shufflemaster'),
        );
        expect(capturedBody!['buildDate'], equals('12/06/2026'));
      },
    );

    test(
      'fetchCurrentAppData falls back to captured privacy variables on error',
      () async {
        PackageInfo.setMockInitialValues(
          appName: 'Shuffle Master',
          packageName: 'com.stefanronnkvist.paid.shufflemaster',
          version: '0.1.31',
          buildNumber: '32',
          buildSignature: '',
        );
        await captureBootVariables(bootDate: DateTime(2026, 12, 6));

        final mockClient = MockClient((request) async {
          throw Exception('Offline');
        });

        final currentApp = await fetchCurrentAppData(client: mockClient);
        expect(currentApp.developer, equals('Stefan Ronnkvist'));
        expect(currentApp.appName, equals('Shuffle Master'));
        expect(
          currentApp.packageName,
          equals('com.stefanronnkvist.paid.shufflemaster'),
        );
        expect(currentApp.buildDate, equals('12/06/2026'));
      },
    );

    test(
      'fetchCurrentAppData finds entry in remote CSV when present',
      () async {
        PackageInfo.setMockInitialValues(
          appName: 'Shuffle Master',
          packageName: 'com.stefanronnkvist.paid.shufflemaster',
          version: '0.1.31',
          buildNumber: '32',
          buildSignature: '',
        );

        const csvContent =
            '''developer,app_name,package_name,build_date,version_number
"Stefan Ronnkvist","Shuffle Master",com.stefanronnkvist.paid.shufflemaster,12/06/2026,0.1.31+32
''';

        final mockClient = MockClient((request) async {
          if (request.url.toString() == projectsCsvUrl) {
            return http.Response.bytes(utf8.encode(csvContent), 200);
          }
          return http.Response('Not Found', 404);
        });

        final currentApp = await fetchCurrentAppData(client: mockClient);
        expect(currentApp.developer, equals('Stefan Ronnkvist'));
        expect(currentApp.appName, equals('Shuffle Master'));
        expect(
          currentApp.packageName,
          equals('com.stefanronnkvist.paid.shufflemaster'),
        );
        expect(currentApp.buildDate, equals('12/06/2026'));
        expect(currentApp.versionNumber, equals('0.1.31+32'));
      },
    );
  });

  group('PrivacyTab widget', () {
    testWidgets('renders privacy policy and warranty heading standalone', (
      WidgetTester tester,
    ) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          'developer,app_name,package_name,build_date\n'
          'Stefan Ronnkvist,Shuffle Master,com.stefanronnkvist.paid.shufflemaster,12/06/2026\n',
          200,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PrivacyTab(client: mockClient)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Privacy Policy and Warranty'), findsOneWidget);
      for (final heading in <String>[
        'Information Collection',
        'Data Storage',
        'How Information Is Used',
        'Information Sharing',
        'Third-Party Services',
        'Projects',
        'Warranty Disclaimer',
        'Policy Changes',
      ]) {
        expect(find.text(heading), findsOneWidget, reason: heading);
      }
    });

    testWidgets('uses theme colors and avoids washed out text in dark mode', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(body: PrivacyTab()),
        ),
      );
      final titleText = tester.widget<Text>(
        find.text('Privacy Policy and Warranty'),
      );
      expect(titleText.style?.color, isNotNull);
      expect(titleText.style!.color!.computeLuminance(), greaterThan(0.5));
    });

    testWidgets('HomeTabsPage shows PrivacyTab when Privacy tab is selected', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(2400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      PrivacyKit.client = MockClient((request) async {
        return http.Response(
          'developer,app_name,package_name,build_date\n'
          'Stefan Ronnkvist,Shuffle Master,com.stefanronnkvist.paid.shufflemaster,12/06/2026\n',
          200,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: HomeTabsPage(
            selectedCardBackIndex: 0,
            onCardBackSelected: (_) {},
          ),
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.text('Privacy'));
      await tester.tap(find.text('Privacy'));
      await tester.pumpAndSettle();

      expect(find.byType(PrivacyTab), findsOneWidget);
      expect(find.text('Privacy Policy and Warranty'), findsOneWidget);
    });
  });
}

