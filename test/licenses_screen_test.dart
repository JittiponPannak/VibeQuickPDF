import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vibe_quick_pdf/l10n/app_localizations.dart';
import 'package:vibe_quick_pdf/main.dart';
import 'package:vibe_quick_pdf/models/pdf_file.dart';
import 'package:vibe_quick_pdf/screens/home_screen.dart';
import 'package:vibe_quick_pdf/screens/licenses_screen.dart';
import 'package:vibe_quick_pdf/services/file_service.dart';

class _TestFileService extends FileService {
  _TestFileService() : super(isAndroid: false);

  @override
  Future<bool?> loadSimpleModePreference() async => false;

  @override
  Future<bool?> loadLegacyUiPreference() async => false;

  @override
  Future<List<PdfFile>> getPdfFiles() async => [];
}

Widget _buildTestApp(Widget home, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() {
    appLegacyUiNotifier.value = false;
    appSimpleModeNotifier.value = false;
    appLocaleNotifier.value = const Locale('en');
    tempDir = Directory.systemTemp.createTempSync('vibe_licenses_test_');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/package_info'),
          (MethodCall methodCall) async {
            if (methodCall.method == 'getAll') {
              return <String, dynamic>{
                'appName': 'VibeQuickPDF',
                'packageName': 'com.jittiponpannak.vibe_quick_pdf',
                'version': '1.4.0',
                'buildNumber': '1',
              };
            }
            return null;
          },
        );

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async => tempDir.path,
        );
  });

  tearDown(() {
    appLegacyUiNotifier.value = false;
    appSimpleModeNotifier.value = false;
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
    'HomeScreen overflow menu shows Licenses below GitHub and navigates to LicensesScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestApp(HomeScreen(fileService: _TestFileService())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('Licenses'), findsOneWidget);

      final githubY = tester.getCenter(find.text('GitHub')).dy;
      final licensesY = tester.getCenter(find.text('Licenses')).dy;
      expect(licensesY, greaterThan(githubY));

      await tester.tap(find.text('Licenses'));
      await tester.pumpAndSettle();

      expect(find.byType(LicensesScreen), findsOneWidget);
      expect(find.text('Open Source Licenses'), findsOneWidget);
      expect(find.text('VibeQuickPDF'), findsOneWidget);
      expect(find.text('Released under the MIT License'), findsOneWidget);
    },
  );

  testWidgets(
    'LicensesScreen lists dependencies, filters by search and Direct chip, and opens license detail',
    (WidgetTester tester) async {
      final sampleEntries = [
        LicenseEntryWithLineBreaks(
          ['pdf'],
          'Apache License 2.0\n\nCopyright pdf authors',
        ),
        LicenseEntryWithLineBreaks(
          ['archive'],
          'MIT License\n\nCopyright archive authors',
        ),
        LicenseEntryWithLineBreaks(
          ['transitive_helper'],
          'BSD 3-Clause License\n\nCopyright helper authors',
        ),
      ];

      await tester.pumpWidget(
        _buildTestApp(
          LicensesScreen(
            version: '1.4.0',
            licensesStreamFactory: () => Stream.fromIterable(sampleEntries),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Libraries & Dependencies (3)'), findsOneWidget);
      expect(find.text('archive'), findsOneWidget);
      expect(find.text('pdf'), findsOneWidget);
      expect(find.text('transitive_helper'), findsOneWidget);

      // Direct badges for direct dependencies (chip also says "Direct", plus 2 badges)
      expect(find.text('Direct'), findsNWidgets(3));

      // Filter by Direct chip
      await tester.tap(find.widgetWithText(ChoiceChip, 'Direct'));
      await tester.pumpAndSettle();

      expect(find.text('Libraries & Dependencies (2)'), findsOneWidget);
      expect(find.text('transitive_helper'), findsNothing);
      expect(find.text('pdf'), findsOneWidget);

      // Switch back to All and search
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'helper');
      await tester.pumpAndSettle();

      expect(find.text('Libraries & Dependencies (1)'), findsOneWidget);
      expect(find.text('transitive_helper'), findsOneWidget);
      expect(find.text('pdf'), findsNothing);

      // Tap library to view full license text
      await tester.tap(find.text('transitive_helper'));
      await tester.pumpAndSettle();

      expect(find.byType(PackageLicenseDetailScreen), findsOneWidget);
      expect(find.text('BSD 3-Clause License'), findsOneWidget);
      expect(find.text('Copyright helper authors'), findsOneWidget);

      // Navigate back and view VibeQuickPDF MIT license
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('VibeQuickPDF'));
      await tester.pumpAndSettle();

      expect(find.byType(PackageLicenseDetailScreen), findsOneWidget);
      expect(find.text('MIT License'), findsOneWidget);
      expect(find.text('Copyright (c) 2026 Jittipon Pannak'), findsOneWidget);
    },
  );

  testWidgets('LicensesScreen localizes labels in Thai', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        LicensesScreen(
          version: '1.4.0',
          licensesStreamFactory: () => const Stream.empty(),
        ),
        locale: const Locale('th'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('สัญญาอนุญาตโอเพนซอร์ส'), findsOneWidget);
    expect(find.text('เผยแพร่ภายใต้สัญญาอนุญาต MIT'), findsOneWidget);
    expect(find.text('ไม่พบข้อมูลสัญญาอนุญาต'), findsOneWidget);
  });
}
