import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_sharing_intent/flutter_sharing_intent.dart';
import 'package:flutter_sharing_intent/model/sharing_file.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../models/pdf_file.dart';
import '../services/file_service.dart';
import '../services/pdf_service.dart';
import '../services/archive_service.dart';
import '../widgets/shared_media_dialog.dart';
import '../main.dart';

import 'conversion_screen.dart';

class HomeScreen extends StatefulWidget {
  final FileService? fileService;
  final PdfService? pdfService;
  final Future<List<XFile>> Function()? pickImagesOverride;
  final Future<bool> Function(Uri url)? launchUrlOverride;

  const HomeScreen({
    super.key,
    this.fileService,
    this.pdfService,
    this.pickImagesOverride,
    this.launchUrlOverride,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final FileService _fileService = widget.fileService ?? FileService();
  late final PdfService _pdfService = widget.pdfService ?? PdfService();
  final ImagePicker _picker = ImagePicker();
  List<PdfFile> _pdfFiles = [];
  bool _isLoading = true;
  bool _isConversionScreenOpen = false;
  bool _userChangedSimpleMode = false;
  String _version = '';
  late final Future<void> _simpleModeLoadFuture;
  late StreamSubscription _intentMediaStreamSubscription;

  @override
  void initState() {
    super.initState();
    _simpleModeLoadFuture = _loadSimpleMode();
    _loadFiles();
    _initPackageInfo();

    // For sharing images coming from outside the app while the app is in the memory
    _intentMediaStreamSubscription = FlutterSharingIntent.instance
        .getMediaStream()
        .listen(
          (List<SharedFile> value) {
            if (value.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _handleSharedMedia(value);
              });
            }
          },
          onError: (err) {
            debugPrint("getMediaStream error: $err");
          },
        );

    // For sharing images coming from outside the app while the app is closed
    FlutterSharingIntent.instance.getInitialSharing().then((
      List<SharedFile> value,
    ) {
      if (value.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _handleSharedMedia(value);
        });
      }
    });
  }

  Future<void> _loadSimpleMode() async {
    final saved = await _fileService.loadSimpleModePreference();
    if (saved != null && !_userChangedSimpleMode && mounted) {
      appSimpleModeNotifier.value = saved;
    }
  }

  void _toggleSimpleMode() {
    _userChangedSimpleMode = true;
    final nextValue = !appSimpleModeNotifier.value;
    appSimpleModeNotifier.value = nextValue;
    _fileService.saveSimpleModePreference(nextValue);
  }

  static final Uri _githubUri = Uri.parse(
    'https://github.com/JittiponPannak/VibeQuickPDF',
  );

  Future<void> _openGithub() async {
    final l10n = AppLocalizations.of(context);
    try {
      final launched = widget.launchUrlOverride != null
          ? await widget.launchUrlOverride!(_githubUri)
          : await launchUrl(_githubUri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.cannotOpenGithub)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.cannotOpenGithub)),
        );
      }
    }
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _version = info.version;
      });
    }
  }

  void _handleSharedMedia(List<SharedFile> sharedFiles) async {
    if (_isConversionScreenOpen) return;

    final validPaths = sharedFiles
        .map((f) => f.value)
        .where((val) => val != null && val.isNotEmpty)
        .cast<String>()
        .toList();
    if (validPaths.isEmpty) return;

    FlutterSharingIntent.instance.reset();

    final archiveService = ArchiveService();
    final xFiles = await archiveService.resolveImagesFromSharedPaths(validPaths);

    if (xFiles.isEmpty) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.noImagesInArchive)),
        );
      }
      return;
    }

    await _handleResolvedSharedImages(xFiles);
  }

  @visibleForTesting
  Future<void> handleSharedImagesForTest(List<XFile> images) =>
      _handleResolvedSharedImages(images);

  Future<void> _handleResolvedSharedImages(List<XFile> xFiles) async {
    await _simpleModeLoadFuture;
    if (!mounted) return;

    final action = await showSharedMediaApplicationDialog(
      context: context,
      count: xFiles.length,
      isSimpleMode: appSimpleModeNotifier.value,
    );

    if (!mounted || action == null) return;

    if (action == SharedMediaAction.quickPdf) {
      await _processQuickExport(xFiles);
      return;
    }

    if (action == SharedMediaAction.saveToDisk) {
      await _processSimpleSavePdf(xFiles);
      return;
    }

    final List<XFile> imagesToOpen;
    if (action == SharedMediaAction.append) {
      imagesToOpen = [...ConversionScreen.currentDraftImages, ...xFiles];
    } else {
      ConversionScreen.currentDraftImages.clear();
      imagesToOpen = xFiles;
    }
    ConversionScreen.currentDraftImages = List.from(imagesToOpen);

    _isConversionScreenOpen = true;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConversionScreen(initialImages: imagesToOpen),
      ),
    );
    _isConversionScreenOpen = false;
    if (result == true) {
      _loadFiles();
    }
  }

  Future<T?> _runWithGeneratingDialog<T>(Future<T> Function() task) async {
    final l10n = AppLocalizations.of(context);
    bool dialogOpen = false;
    try {
      if (!mounted) return null;

      dialogOpen = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    l10n.generatingPdfWait,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ),
      ).then((_) => dialogOpen = false);

      return await task();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.cannotCreatePdf(e))),
        );
      }
      return null;
    } finally {
      if (dialogOpen && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        dialogOpen = false;
      }
    }
  }

  Future<void> _processQuickExport(List<XFile> images) async {
    final l10n = AppLocalizations.of(context);
    final success = await _runWithGeneratingDialog(() async {
      final paths = images.map((e) => e.path).toList();
      final pdfBytes = await _pdfService.createPdfFromImages(paths);
      return _fileService.sharePdfBytes(
        pdfBytes,
        'QuickPDF',
        shareText: l10n.shareWatermark,
      );
    });

    if (success == false && mounted) {
      _showRetryShareDialog(() => _processQuickExport(images));
    }
  }

  Future<void> _processSimpleSavePdf(List<XFile> images) async {
    final l10n = AppLocalizations.of(context);
    final saved = await _runWithGeneratingDialog(() async {
      final paths = images.map((e) => e.path).toList();
      final pdfBytes = await _pdfService.createPdfFromImages(paths);
      await _fileService.savePdf(l10n.defaultFileName, pdfBytes);
      return true;
    });

    if (saved == true && mounted) {
      await _loadFiles();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.pdfCreatedSuccess)),
        );
      }
    }
  }

  Future<void> _pickAndConvertSimplePdf() async {
    final l10n = AppLocalizations.of(context);
    try {
      final List<XFile> images = widget.pickImagesOverride != null
          ? await widget.pickImagesOverride!()
          : await _picker.pickMultiImage();
      if (!mounted || images.isEmpty) return;
      await _processSimpleSavePdf(images);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.cannotPickImages(e))),
        );
      }
    }
  }

  @override
  void dispose() {
    _intentMediaStreamSubscription.cancel();
    super.dispose();
  }

  Future<void> _loadFiles() async {
    setState(() {
      _isLoading = true;
    });
    final files = await _fileService.getPdfFiles();
    setState(() {
      _pdfFiles = files;
      _isLoading = false;
    });
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _importPdfFromFile() async {
    final l10n = AppLocalizations.of(context);
    final result = await _fileService.importPdfFromFile();
    if (!mounted) return;

    switch (result.status) {
      case ImportPdfStatus.imported:
        await _loadFiles();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.pdfImportedSuccess)),
          );
        }
        break;
      case ImportPdfStatus.alreadyRegistered:
        await _loadFiles();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.pdfAlreadyRegistered)),
          );
        }
        break;
      case ImportPdfStatus.unsupported:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.importPdfUnsupported)),
        );
        break;
      case ImportPdfStatus.error:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.cannotImportPdf(result.errorMessage ?? '')),
          ),
        );
        break;
      case ImportPdfStatus.cancelled:
        break;
    }
  }

  void _confirmDelete(PdfFile file) {
    final l10n = AppLocalizations.of(context);
    if (file.isImported) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.deleteImportedPdfTitle),
          content: Text(l10n.deleteImportedPdfConfirm(file.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _fileService.unregisterPdf(file.path);
                _loadFiles();
              },
              child: Text(l10n.removeFromListOnly),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final deleted = await _fileService.deletePdfAndUnregister(file);
                if (!deleted && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.cannotDeleteFile)),
                  );
                }
                _loadFiles();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(l10n.deleteFileFromDevice),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deletePdfTitle),
        content: Text(l10n.deletePdfConfirm(file.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final deleted = await _fileService.deletePdfAndUnregister(file);
              if (!deleted && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.cannotDeleteFile)),
                );
              }
              _loadFiles();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  void _showRetryShareDialog(Future<void> Function() onRetry) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.shareFailedTitle),
        content: Text(l10n.shareFailedMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onRetry();
            },
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ValueListenableBuilder<bool>(
      valueListenable: appSimpleModeNotifier,
      builder: (context, isSimpleMode, _) => Scaffold(
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Image.asset('assets/icon.png'),
          ),
          flexibleSpace: SafeArea(
            bottom: false,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.appTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (_version.isNotEmpty || isSimpleMode)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_version.isNotEmpty)
                          Text(
                            'v$_version',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                        if (_version.isNotEmpty && isSimpleMode)
                          const SizedBox(width: 6),
                        if (isSimpleMode)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l10n.simpleMode,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.only(right: 4),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              tooltip: l10n.isThai ? 'ตัวเลือก' : 'Menu',
              onSelected: (String value) {
                if (value == 'refresh') {
                  _loadFiles();
                } else if (value == 'import_pdf') {
                  _importPdfFromFile();
                } else if (value == 'simple_mode') {
                  _toggleSimpleMode();
                } else if (value == 'theme') {
                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  appThemeModeNotifier.value =
                      isDark ? ThemeMode.light : ThemeMode.dark;
                } else if (value == 'lang_system') {
                  appLocaleNotifier.value = null;
                } else if (value == 'lang_th') {
                  appLocaleNotifier.value = const Locale('th');
                } else if (value == 'lang_en') {
                  appLocaleNotifier.value = const Locale('en');
                } else if (value == 'github') {
                  _openGithub();
                }
              },
              itemBuilder: (BuildContext context) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return [
                  PopupMenuItem<String>(
                    value: 'simple_mode',
                    child: Row(
                      children: [
                        Icon(
                          isSimpleMode
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          size: 20,
                          color: isSimpleMode
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.simpleMode)),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem<String>(
                    value: 'refresh',
                    child: Row(
                      children: [
                        const Icon(Icons.refresh, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.refresh)),
                      ],
                    ),
                  ),
                  if (!isSimpleMode)
                    PopupMenuItem<String>(
                      value: 'import_pdf',
                      child: Row(
                        children: [
                          const Icon(Icons.file_open, size: 20),
                          const SizedBox(width: 12),
                          Expanded(child: Text(l10n.importPdfFromFile)),
                        ],
                      ),
                    ),
                  PopupMenuItem<String>(
                    value: 'theme',
                    child: Row(
                      children: [
                        Icon(
                          isDark ? Icons.light_mode : Icons.dark_mode,
                          size: 20,
                          color: isDark ? Colors.amber : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isDark ? l10n.themeLight : l10n.themeDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem<String>(
                    value: 'lang_system',
                    child: Row(
                      children: [
                        if (appLocaleNotifier.value == null)
                          const Icon(Icons.check, size: 18)
                        else
                          const SizedBox(width: 18),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.languageSystem)),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'lang_th',
                    child: Row(
                      children: [
                        if (appLocaleNotifier.value?.languageCode == 'th')
                          const Icon(Icons.check, size: 18)
                        else
                          const SizedBox(width: 18),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.languageThai)),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'lang_en',
                    child: Row(
                      children: [
                        if (appLocaleNotifier.value?.languageCode == 'en')
                          const Icon(Icons.check, size: 18)
                        else
                          const SizedBox(width: 18),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.languageEnglish)),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem<String>(
                    value: 'github',
                    child: Row(
                      children: [
                        const Icon(Icons.code, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.github)),
                      ],
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _pdfFiles.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.picture_as_pdf,
                      size: 64,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade600
                          : Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.emptyPdfListMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: _pdfFiles.length,
                itemBuilder: (context, index) {
                  final file = _pdfFiles[index];
                  final isZip = file.name.toLowerCase().endsWith('.zip');
                  final subtitleParts = [
                    DateFormat(
                      'MMM d, yyyy HH:mm',
                      l10n.locale.toString(),
                    ).format(file.createdAt),
                    _formatSize(file.size),
                    if (file.isImported) l10n.importedBadge,
                  ];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    elevation: 2,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            isZip ? Colors.amber.shade700 : Colors.redAccent,
                        child: Icon(
                          isZip ? Icons.folder_zip : Icons.picture_as_pdf,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        file.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(subtitleParts.join(' • ')),
                      onTap: () =>
                          _fileService.openPdf(file.path, fileName: file.name),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.share, color: Colors.blue),
                            tooltip: l10n.share,
                            onPressed: () async {
                              final success = await _fileService.sharePdf(
                                file.path,
                                shareText: l10n.shareWatermark,
                                fileName: file.name,
                              );
                              if (!success && context.mounted) {
                                _showRetryShareDialog(
                                  () => _fileService.sharePdf(
                                    file.path,
                                    shareText: l10n.shareWatermark,
                                    fileName: file.name,
                                  ),
                                );
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: l10n.delete,
                            onPressed: () => _confirmDelete(file),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 64,
              child: ElevatedButton.icon(
                onPressed: isSimpleMode
                    ? _pickAndConvertSimplePdf
                    : () async {
                        _isConversionScreenOpen = true;
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ConversionScreen(),
                          ),
                        );
                        _isConversionScreenOpen = false;
                        if (result == true) {
                          _loadFiles();
                        }
                      },
                icon: Icon(
                  isSimpleMode ? Icons.add_photo_alternate : Icons.add,
                  size: 28,
                ),
                label: Text(
                  isSimpleMode ? l10n.simpleCreatePdf : l10n.createPdf,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
