import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vibe_quick_pdf/l10n/app_localizations.dart';
import 'package:vibe_quick_pdf/main.dart';
import 'package:vibe_quick_pdf/models/pdf_file.dart';
import 'package:vibe_quick_pdf/screens/conversion_screen.dart';
import 'package:vibe_quick_pdf/screens/home_screen.dart';
import 'package:vibe_quick_pdf/services/file_service.dart';
import 'package:vibe_quick_pdf/widgets/conversion/legacy_conversion_view.dart';
import 'package:vibe_quick_pdf/widgets/conversion/modern_conversion_view.dart';
import 'package:vibe_quick_pdf/widgets/home/legacy_home_view.dart';
import 'package:vibe_quick_pdf/widgets/home/modern_home_view.dart';

class _TestFileService extends FileService {
  final List<PdfFile> storedFiles = [];
  bool? persistedSimpleMode;
  bool? persistedLegacyUi;

  _TestFileService() : super(isAndroid: false);

  @override
  Future<bool?> loadSimpleModePreference() async => persistedSimpleMode;

  @override
  Future<void> saveSimpleModePreference(bool enabled) async {
    persistedSimpleMode = enabled;
  }

  @override
  Future<bool?> loadLegacyUiPreference() async => persistedLegacyUi;

  @override
  Future<void> saveLegacyUiPreference(bool enabled) async {
    persistedLegacyUi = enabled;
  }

  @override
  Future<List<PdfFile>> getPdfFiles() async => List.from(storedFiles);
}

Widget _buildApp(Widget home, {Locale locale = const Locale('en')}) {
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
    tempDir = Directory.systemTemp.createTempSync('vibe_legacy_ui_test_');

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

  test(
    'FileService persists legacyUi preference without creating file on read and preserves simpleMode',
    () async {
      final service = FileService(isAndroid: false);

      expect(await service.loadLegacyUiPreference(), isNull);
      expect(File('${tempDir.path}/vibe_settings.json').existsSync(), isFalse);

      await service.saveSimpleModePreference(true);
      await service.saveLegacyUiPreference(true);

      expect(await service.loadSimpleModePreference(), isTrue);
      expect(await service.loadLegacyUiPreference(), isTrue);

      await service.saveLegacyUiPreference(false);
      expect(await service.loadSimpleModePreference(), isTrue);
      expect(await service.loadLegacyUiPreference(), isFalse);
    },
  );

  testWidgets(
    'HomeScreen toggles Legacy UI from ... menu and switches Home layout and persistence',
    (WidgetTester tester) async {
      final fakeFileService = _TestFileService()
        ..storedFiles.add(
          PdfFile(
            name: 'Invoice.pdf',
            path: '/tmp/Invoice.pdf',
            createdAt: DateTime(2026, 11, 29, 10, 30),
            size: 2048,
          ),
        );

      await tester.pumpWidget(
        _buildApp(HomeScreen(fileService: fakeFileService)),
      );
      await tester.pumpAndSettle();

      // Default is ModernHomeView with hero tiles and labeled document card actions
      expect(find.byType(ModernHomeView), findsOneWidget);
      expect(find.byType(LegacyHomeView), findsNothing);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Gallery'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      // Open ... menu and toggle Legacy UI ON
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text('Legacy UI'), findsOneWidget);

      await tester.tap(find.text('Legacy UI'));
      await tester.pumpAndSettle();

      expect(appLegacyUiNotifier.value, isTrue);
      expect(fakeFileService.persistedLegacyUi, isTrue);
      expect(find.byType(LegacyHomeView), findsOneWidget);
      expect(find.byType(ModernHomeView), findsNothing);
      expect(find.text('Camera'), findsNothing);
      expect(find.text('Open'), findsNothing);
      expect(find.text('Switched to Legacy UI'), findsOneWidget);

      // Re-open ... menu in Legacy UI and toggle Legacy UI OFF
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Legacy UI'));
      await tester.pumpAndSettle();

      expect(appLegacyUiNotifier.value, isFalse);
      expect(fakeFileService.persistedLegacyUi, isFalse);
      expect(find.byType(ModernHomeView), findsOneWidget);
      expect(find.text('Switched to New Easy UI'), findsOneWidget);
    },
  );

  testWidgets(
    'ConversionScreen switches between ModernConversionView and LegacyConversionView',
    (WidgetTester tester) async {
      final testImages = [XFile('page_1.png')];

      await tester.pumpWidget(
        _buildApp(ConversionScreen(initialImages: testImages)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ModernConversionView), findsOneWidget);
      expect(find.byType(LegacyConversionView), findsNothing);
      expect(find.text('1 Combined File'), findsOneWidget);

      // Switch to Legacy UI
      appLegacyUiNotifier.value = true;
      await tester.pumpAndSettle();

      expect(find.byType(LegacyConversionView), findsOneWidget);
      expect(find.byType(ModernConversionView), findsNothing);
      expect(find.text('Export Format'), findsOneWidget);
      expect(find.text('Merge into single PDF'), findsOneWidget);
    },
  );

  testWidgets(
    'HomeScreen loads persisted Legacy UI preference on startup',
    (WidgetTester tester) async {
      final fakeFileService = _TestFileService()..persistedLegacyUi = true;

      await tester.pumpWidget(
        _buildApp(HomeScreen(fileService: fakeFileService)),
      );
      await tester.pumpAndSettle();

      expect(appLegacyUiNotifier.value, isTrue);
      expect(find.byType(LegacyHomeView), findsOneWidget);
      expect(find.byType(ModernHomeView), findsNothing);
    },
  );
}
