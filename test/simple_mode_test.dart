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
import 'package:vibe_quick_pdf/widgets/shared_media_dialog.dart';

class _TestPdfService extends PdfService {
  List<String>? lastPaths;

  @override
  Future<List<int>> createPdfFromImages(List<String> imagePaths) async {
    lastPaths = List.from(imagePaths);
    return [0x25, 0x50, 0x44, 0x46, 0x2D];
  }
}

class _TestFileService extends FileService {
  final List<PdfFile> storedFiles = [];
  bool? persistedSimpleMode;
  String? lastSharedName;
  List<int>? lastSharedBytes;

  _TestFileService() : super(isAndroid: false);

  @override
  Future<bool?> loadSimpleModePreference() async => persistedSimpleMode;

  @override
  Future<void> saveSimpleModePreference(bool enabled) async {
    persistedSimpleMode = enabled;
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

  @override
  Future<bool> sharePdfBytes(
    List<int> bytes,
    String displayName, {
    String? shareText,
  }) async {
    lastSharedName = displayName;
    lastSharedBytes = bytes;
    return true;
  }
}

const List<int> _minimalPngBytes = [
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82,
  0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196,
  137, 0, 0, 0, 10, 73, 68, 65, 84, 120, 156, 99, 0, 1, 0, 0,
  5, 0, 1, 13, 10, 45, 180, 0, 0, 0, 0, 73, 69, 78, 68, 174,
  66, 96, 130,
];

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
    appSimpleModeNotifier.value = false;
    appLocaleNotifier.value = const Locale('en');
    tempDir = Directory.systemTemp.createTempSync('vibe_simple_mode_test_');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/package_info'),
          (MethodCall methodCall) async {
            if (methodCall.method == 'getAll') {
              return <String, dynamic>{
                'appName': 'VibeQuickPDF',
                'packageName': 'com.jittiponpannak.vibe_quick_pdf',
                'version': '1.3.2',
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
    appSimpleModeNotifier.value = false;
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('FileService persists Simple Mode preference without creating file on read', () async {
    final service = FileService(isAndroid: false);

    expect(await service.loadSimpleModePreference(), isNull);
    expect(File('${tempDir.path}/vibe_settings.json').existsSync(), isFalse);

    await service.saveSimpleModePreference(true);
    expect(await service.loadSimpleModePreference(), isTrue);

    await service.saveSimpleModePreference(false);
    expect(await service.loadSimpleModePreference(), isFalse);
  });

  testWidgets('HomeScreen toggles Simple Mode from dropdown and hides unnecessary options', (
    WidgetTester tester,
  ) async {
    final fakeFileService = _TestFileService();

    await tester.pumpWidget(
      _buildTestApp(HomeScreen(fileService: fakeFileService)),
    );
    await tester.pumpAndSettle();

    // Initially in standard mode
    expect(find.text('Create PDF'), findsOneWidget);
    expect(find.text('Select Images to PDF'), findsNothing);

    // Open ... menu and verify Simple Mode + Import PDF From File are present
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    expect(find.text('Simple Mode'), findsOneWidget);
    expect(find.text('Import PDF From File'), findsOneWidget);

    // Toggle Simple Mode ON
    await tester.tap(find.text('Simple Mode'));
    await tester.pumpAndSettle();

    expect(appSimpleModeNotifier.value, isTrue);
    expect(fakeFileService.persistedSimpleMode, isTrue);
    expect(find.text('Select Images to PDF'), findsOneWidget);
    expect(find.text('Create PDF'), findsNothing);
    expect(find.text('Simple Mode'), findsOneWidget); // header badge

    // Re-open ... menu: Import PDF From File should be hidden in Simple Mode
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    expect(find.text('Import PDF From File'), findsNothing);
    expect(find.text('Simple Mode'), findsWidgets);

    // Toggle Simple Mode OFF
    await tester.tap(find.text('Simple Mode').last);
    await tester.pumpAndSettle();

    expect(appSimpleModeNotifier.value, isFalse);
    expect(fakeFileService.persistedSimpleMode, isFalse);
    expect(find.text('Create PDF'), findsOneWidget);
  });

  testWidgets('Simple Mode converts selected images directly into PDF without opening ConversionScreen', (
    WidgetTester tester,
  ) async {
    final imgFile = File('${tempDir.path}/sample.png')
      ..writeAsBytesSync(_minimalPngBytes);
    final fakeFileService = _TestFileService()..persistedSimpleMode = true;
    final fakePdfService = _TestPdfService();

    await tester.pumpWidget(
      _buildTestApp(
        HomeScreen(
          fileService: fakeFileService,
          pdfService: fakePdfService,
          pickImagesOverride: () async => [XFile(imgFile.path)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Select Images to PDF'), findsOneWidget);

    await tester.tap(find.text('Select Images to PDF'));
    await tester.pumpAndSettle();

    expect(find.byType(ConversionScreen), findsNothing);
    expect(fakePdfService.lastPaths, [imgFile.path]);
    expect(fakeFileService.storedFiles.length, 1);
    expect(fakeFileService.storedFiles.first.name, 'Document.pdf');
    expect(find.text('Document.pdf'), findsOneWidget);
    expect(find.text('PDF created successfully!'), findsOneWidget);
  });

  testWidgets('Simple Mode cancelling image selection does not create a PDF', (
    WidgetTester tester,
  ) async {
    final fakeFileService = _TestFileService()..persistedSimpleMode = true;

    await tester.pumpWidget(
      _buildTestApp(
        HomeScreen(
          fileService: fakeFileService,
          pickImagesOverride: () async => <XFile>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select Images to PDF'));
    await tester.pumpAndSettle();

    expect(fakeFileService.storedFiles, isEmpty);
  });

  testWidgets('showSharedMediaApplicationDialog in Simple Mode shows only Quick PDF & Share and Convert to PDF & Save', (
    WidgetTester tester,
  ) async {
    SharedMediaAction? chosenAction;

    await tester.pumpWidget(
      _buildTestApp(
        Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                chosenAction = await showSharedMediaApplicationDialog(
                  context: context,
                  count: 2,
                  isSimpleMode: true,
                );
              },
              child: const Text('Open Dialog'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Quick PDF & Share'), findsOneWidget);
    expect(find.text('Convert to PDF & Save'), findsOneWidget);
    expect(find.text('Append to current list'), findsNothing);
    expect(
      find.text('Create new list (insert as first element)'),
      findsNothing,
    );

    await tester.tap(find.text('Convert to PDF & Save'));
    await tester.pumpAndSettle();

    expect(chosenAction, SharedMediaAction.saveToDisk);
  });

  testWidgets('HomeScreen in Simple Mode handles received image with Quick PDF & Share or Save to Disk', (
    WidgetTester tester,
  ) async {
    final imgFile = File('${tempDir.path}/shared.png')
      ..writeAsBytesSync(_minimalPngBytes);
    final fakeFileService = _TestFileService()..persistedSimpleMode = true;
    final fakePdfService = _TestPdfService();
    final homeKey = GlobalKey();

    await tester.pumpWidget(
      _buildTestApp(
        HomeScreen(
          key: homeKey,
          fileService: fakeFileService,
          pdfService: fakePdfService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1) Receive image and choose Quick PDF & Share
    final dynamic state = homeKey.currentState;
    final future1 = state.handleSharedImagesForTest([XFile(imgFile.path)]) as Future<void>;
    await tester.pumpAndSettle();

    expect(find.text('Quick PDF & Share'), findsOneWidget);
    expect(find.text('Convert to PDF & Save'), findsOneWidget);
    expect(find.text('Append to current list'), findsNothing);

    await tester.tap(find.text('Quick PDF & Share'));
    await tester.pumpAndSettle();
    await future1;

    expect(fakePdfService.lastPaths, [imgFile.path]);
    expect(fakeFileService.lastSharedName, 'QuickPDF');
    expect(fakeFileService.lastSharedBytes, isNotEmpty);
    expect(fakeFileService.storedFiles, isEmpty);

    // 2) Receive image and choose Convert to PDF & Save
    final future2 = state.handleSharedImagesForTest([XFile(imgFile.path)]) as Future<void>;
    await tester.pumpAndSettle();

    await tester.tap(find.text('Convert to PDF & Save'));
    await tester.pumpAndSettle();
    await future2;

    expect(fakeFileService.storedFiles.length, 1);
    expect(find.text('Document.pdf'), findsOneWidget);
    expect(find.text('PDF created successfully!'), findsOneWidget);
  });

  testWidgets('HomeScreen menu separates Simple Mode and Refresh with a divider and links to GitHub', (
    WidgetTester tester,
  ) async {
    final fakeFileService = _TestFileService();
    Uri? launchedUri;

    await tester.pumpWidget(
      _buildTestApp(
        HomeScreen(
          fileService: fakeFileService,
          launchUrlOverride: (Uri uri) async {
            launchedUri = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // Verify separator exists between Simple Mode and Refresh
    final simpleModeY = tester.getCenter(find.text('Simple Mode')).dy;
    final refreshY = tester.getCenter(find.text('Refresh')).dy;
    final dividers = tester.widgetList<PopupMenuDivider>(
      find.byType(PopupMenuDivider),
    );
    expect(dividers.length, greaterThanOrEqualTo(3));

    final hasSeparatorBetweenSimpleModeAndRefresh = find
        .byType(PopupMenuDivider)
        .evaluate()
        .any((element) {
          final box = element.renderObject as RenderBox;
          final y = box.localToGlobal(Offset.zero).dy + box.size.height / 2;
          return y > simpleModeY && y < refreshY;
        });
    expect(hasSeparatorBetweenSimpleModeAndRefresh, isTrue);

    // Tap GitHub item and verify target URL
    expect(find.text('GitHub'), findsOneWidget);
    await tester.tap(find.text('GitHub'));
    await tester.pumpAndSettle();

    expect(
      launchedUri?.toString(),
      'https://github.com/JittiponPannak/VibeQuickPDF',
    );
  });
}
