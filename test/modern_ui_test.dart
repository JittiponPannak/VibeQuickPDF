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
import 'package:vibe_quick_pdf/services/pdf_service.dart';

class _MockPdfService extends PdfService {
  List<String>? lastPaths;

  @override
  Future<List<int>> createPdfFromImages(List<String> imagePaths) async {
    lastPaths = List.from(imagePaths);
    return [0x25, 0x50, 0x44, 0x46, 0x2D];
  }
}

class _MockFileService extends FileService {
  final List<PdfFile> storedFiles = [];
  bool? persistedSimpleMode;
  bool? persistedLegacyUi;

  _MockFileService() : super(isAndroid: false);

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

  @override
  Future<String> savePdf(String fileName, List<int> bytes) async {
    final name = '$fileName.pdf';
    final path = '/tmp/$name';
    storedFiles.insert(
      0,
      PdfFile(
        name: name,
        path: path,
        createdAt: DateTime(2026, 11, 29, 12, 0),
        size: bytes.length,
      ),
    );
    return path;
  }
}

const List<int> _minimalPngBytes = [
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82,
  0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196,
  137, 0, 0, 0, 10, 73, 68, 65, 84, 120, 156, 99, 0, 1, 0, 0,
  5, 0, 1, 13, 10, 45, 180, 0, 0, 0, 0, 73, 69, 78, 68, 174,
  66, 96, 130,
];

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
    tempDir = Directory.systemTemp.createTempSync('vibe_modern_ui_test_');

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
    'Modern HomeScreen launches ConversionScreen directly from Camera and Gallery tiles',
    (WidgetTester tester) async {
      final camFile = File('${tempDir.path}/cam.png')
        ..writeAsBytesSync(_minimalPngBytes);
      final galFile = File('${tempDir.path}/gal.png')
        ..writeAsBytesSync(_minimalPngBytes);
      final fakeFileService = _MockFileService();

      await tester.pumpWidget(
        _buildApp(
          HomeScreen(
            fileService: fakeFileService,
            captureImageOverride: () async => XFile(camFile.path),
            pickImagesOverride: () async => [XFile(galFile.path)],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Camera hero tile
      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();

      expect(find.byType(ConversionScreen), findsOneWidget);
      expect(find.text('1 photo • 1 PDF file'), findsOneWidget);

      // Navigate back to Home
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Tap Gallery hero tile
      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();

      expect(find.byType(ConversionScreen), findsOneWidget);
      expect(find.text('1 photo • 1 PDF file'), findsOneWidget);
    },
  );

  testWidgets(
    'Modern HomeScreen keeps a single Select Images to PDF hero button in Simple Mode',
    (WidgetTester tester) async {
      final imgFile = File('${tempDir.path}/simple.png')
        ..writeAsBytesSync(_minimalPngBytes);
      final fakeFileService = _MockFileService()..persistedSimpleMode = true;
      final fakePdfService = _MockPdfService();

      await tester.pumpWidget(
        _buildApp(
          HomeScreen(
            fileService: fakeFileService,
            pdfService: fakePdfService,
            pickImagesOverride: () async => [XFile(imgFile.path)],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Single hero button only, no separate Camera/Gallery/Import buttons
      expect(find.text('Select Images to PDF'), findsOneWidget);
      expect(find.text('Camera'), findsNothing);
      expect(find.text('Gallery'), findsNothing);
      expect(find.text('Import PDF'), findsNothing);

      await tester.tap(find.text('Select Images to PDF'));
      await tester.pumpAndSettle();

      expect(fakePdfService.lastPaths, [imgFile.path]);
      expect(fakeFileService.storedFiles.length, 1);
      expect(find.text('Document.pdf'), findsOneWidget);
    },
  );

  testWidgets(
    'Modern ConversionScreen updates output summary and supports 1-tap page reorder and delete',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final img1 = File('${tempDir.path}/p1.png')
        ..writeAsBytesSync(_minimalPngBytes);
      final img2 = File('${tempDir.path}/p2.png')
        ..writeAsBytesSync(_minimalPngBytes);

      await tester.pumpWidget(
        _buildApp(
          ConversionScreen(
            initialImages: [XFile(img1.path), XFile(img2.path)],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 photos • 1 PDF file'), findsOneWidget);
      expect(find.text('Preview'), findsOneWidget);

      // Switch to Separate Files
      await tester.tap(find.text('Separate Files'));
      await tester.pumpAndSettle();
      expect(find.text('2 photos • 2 PDF files'), findsOneWidget);

      // Switch to ZIP
      await tester.tap(find.text('ZIP'));
      await tester.pumpAndSettle();
      expect(find.text('Create ZIP'), findsOneWidget);
      expect(find.text('2 photos • 2 ZIP files'), findsOneWidget);
      expect(find.text('Preview'), findsNothing);

      // Move first page forward via 1-tap arrow_forward button
      await tester.tap(find.byIcon(Icons.arrow_forward).first);
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
      expect(find.text('Page 2'), findsOneWidget);

      // Delete first photo card via 1-tap delete_outline button
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expect(find.text('1 photo • 1 ZIP file'), findsOneWidget);
    },
  );
}
