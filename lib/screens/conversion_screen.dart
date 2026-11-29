import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_sharing_intent/flutter_sharing_intent.dart';
import 'package:flutter_sharing_intent/model/sharing_file.dart';
import 'package:open_filex/open_filex.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../services/pdf_service.dart';
import '../services/file_service.dart';
import '../services/archive_service.dart';
import '../widgets/conversion/legacy_conversion_view.dart';
import '../widgets/conversion/modern_conversion_view.dart';
import '../widgets/shared_media_dialog.dart';

class ConversionScreen extends StatefulWidget {
  final List<XFile>? initialImages;
  static List<XFile> currentDraftImages = [];

  const ConversionScreen({super.key, this.initialImages});

  @override
  State<ConversionScreen> createState() => _ConversionScreenState();
}

class _ConversionScreenState extends State<ConversionScreen> {
  final ImagePicker _picker = ImagePicker();
  final PdfService _pdfService = PdfService();
  final FileService _fileService = FileService();
  final ArchiveService _archiveService = ArchiveService();

  final List<XFile> _selectedImages = [];
  bool _isGenerating = false;
  bool _isPreviewGenerating = false;
  File? _tempPreviewFile;
  String _exportType = 'PDF';
  bool _mergeIntoSingle = true;
  late StreamSubscription _intentMediaStreamSubscription;

  final TextEditingController _fileNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialImages != null) {
      _selectedImages.addAll(widget.initialImages!);
      ConversionScreen.currentDraftImages = List.from(_selectedImages);
    }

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
  }

  @override
  void dispose() {
    _cleanupTempPreviewFile();
    _intentMediaStreamSubscription.cancel();
    _fileNameController.dispose();
    super.dispose();
  }

  void _handleSharedMedia(List<SharedFile> sharedFiles) async {
    final validPaths = sharedFiles
        .map((f) => f.value)
        .where((val) => val != null && val.isNotEmpty)
        .cast<String>()
        .toList();
    if (validPaths.isEmpty) return;

    FlutterSharingIntent.instance.reset(); // clear it

    final xFiles =
        await _archiveService.resolveImagesFromSharedPaths(validPaths);

    if (xFiles.isEmpty) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.noImagesInArchive)),
        );
      }
      return;
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);

    final action = await showSharedMediaApplicationDialog(
      context: context,
      count: xFiles.length,
      isSimpleMode: appSimpleModeNotifier.value,
      isLegacyUi: appLegacyUiNotifier.value,
    );

    if (!mounted || action == null) return;

    if (action == SharedMediaAction.append) {
      setState(() {
        _selectedImages.addAll(xFiles);
        ConversionScreen.currentDraftImages = List.from(_selectedImages);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.imagesAddedSuccess(xFiles.length)),
          ),
        );
      }
    } else if (action == SharedMediaAction.createNew) {
      setState(() {
        _selectedImages.clear();
        _selectedImages.addAll(xFiles);
        ConversionScreen.currentDraftImages = List.from(_selectedImages);
        _fileNameController.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.imagesReplacedSuccess(xFiles.length),
            ),
          ),
        );
      }
    } else if (action == SharedMediaAction.quickPdf) {
      await _processQuickExport(xFiles);
    }
  }

  Future<void> _processQuickExport(List<XFile> images) async {
    final l10n = AppLocalizations.of(context);
    bool dialogOpen = false;
    try {
      if (!mounted) return;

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

      final paths = images.map((e) => e.path).toList();
      final pdfBytes = await _pdfService.createPdfFromImages(paths);
      final success = await _fileService.sharePdfBytes(
        pdfBytes,
        'QuickPDF',
        shareText: l10n.shareWatermark,
      );

      if (dialogOpen && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        dialogOpen = false;
      }

      if (!success && mounted) {
        _showRetryShareDialog(() => _processQuickExport(images));
      }
    } catch (e) {
      if (dialogOpen && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        dialogOpen = false;
      }
      if (mounted) {
        _showError(l10n.cannotCreatePdf(e));
      }
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(images);
        });
      }
    } catch (e) {
      if (mounted) {
        _showError(AppLocalizations.of(context).cannotPickImages(e));
      }
    }
  }

  Future<void> _captureFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        setState(() {
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      if (mounted) {
        _showError(AppLocalizations.of(context).cannotOpenCamera(e));
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _reorderImages(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    if (oldIndex < 0 || oldIndex >= _selectedImages.length) return;
    if (newIndex < 0 || newIndex >= _selectedImages.length) return;

    setState(() {
      final item = _selectedImages.removeAt(oldIndex);
      _selectedImages.insert(newIndex, item);
    });
  }

  void _showReorderModal(int index) {
    final l10n = AppLocalizations.of(context);
    final image = _selectedImages[index];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(image.path),
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.pageNumber(index + 1),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.reorderHint,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: index > 0
                          ? () {
                              Navigator.pop(context);
                              _reorderImages(index, 0);
                            }
                          : null,
                      icon: const Icon(Icons.first_page, size: 20),
                      label: Text(l10n.moveToFirst),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: index > 0
                          ? () {
                              Navigator.pop(context);
                              _reorderImages(index, index - 1);
                            }
                          : null,
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: Text(l10n.movePrevious),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: index < _selectedImages.length - 1
                          ? () {
                              Navigator.pop(context);
                              _reorderImages(index, index + 1);
                            }
                          : null,
                      icon: const Icon(Icons.arrow_forward, size: 18),
                      label: Text(l10n.moveNext),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: index < _selectedImages.length - 1
                          ? () {
                              Navigator.pop(context);
                              _reorderImages(index, _selectedImages.length - 1);
                            }
                          : null,
                      icon: const Icon(Icons.last_page, size: 20),
                      label: Text(l10n.moveToLast),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _removeImage(index);
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: Text(
                    l10n.delete,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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

  Future<void> _generatePdf({required bool share}) async {
    final l10n = AppLocalizations.of(context);
    if (_selectedImages.isEmpty) {
      _showError(l10n.selectAtLeastOneImage);
      return;
    }

    final fileName = _fileNameController.text.trim().isEmpty
        ? l10n.defaultFileName
        : _fileNameController.text.trim();

    setState(() {
      _isGenerating = true;
    });

    try {
      if (_exportType == 'PDF') {
        if (share) {
          bool success = false;
          if (_mergeIntoSingle) {
            final paths = _selectedImages.map((e) => e.path).toList();
            final pdfBytes = await _pdfService.createPdfFromImages(paths);
            success = await _fileService.sharePdfBytes(
              pdfBytes,
              fileName,
              shareText: l10n.shareWatermark,
            );
          } else {
            final files = <MapEntry<String, List<int>>>[];
            for (int i = 0; i < _selectedImages.length; i++) {
              final pdfBytes = await _pdfService.createPdfFromImage(
                _selectedImages[i].path,
              );
              final suffix = _selectedImages.length > 1 ? '_${i + 1}' : '';
              files.add(MapEntry('$fileName$suffix', pdfBytes));
            }
            success = await _fileService.shareMultiplePdfBytes(
              files,
              shareText: l10n.shareWatermark,
            );
          }

          if (mounted) {
            if (!success) {
              _showRetryShareDialog(() => _generatePdf(share: true));
            }
          }
        } else {
          if (_mergeIntoSingle) {
            // Generate single PDF with all images
            final paths = _selectedImages.map((e) => e.path).toList();
            final pdfBytes = await _pdfService.createPdfFromImages(paths);
            await _fileService.savePdf(fileName, pdfBytes);
          } else {
            // Generate one PDF per image
            for (int i = 0; i < _selectedImages.length; i++) {
              final pdfBytes = await _pdfService.createPdfFromImage(
                _selectedImages[i].path,
              );
              final suffix = _selectedImages.length > 1 ? '_${i + 1}' : '';
              await _fileService.savePdf('$fileName$suffix', pdfBytes);
            }
          }

          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.pdfCreatedSuccess)));
            Navigator.pop(
              context,
              true,
            ); // Return true to indicate success and trigger reload
          }
        }
      } else {
        // Export as ZIP
        if (share) {
          bool success = false;
          if (_mergeIntoSingle) {
            final paths = _selectedImages.map((e) => e.path).toList();
            final zipBytes = await _archiveService.createZipFromImages(
              paths,
              baseFileName: fileName,
            );
            success = await _fileService.shareBytes(
              zipBytes,
              fileName,
              extension: 'zip',
              shareText: l10n.shareWatermark,
            );
          } else {
            final files = <MapEntry<String, List<int>>>[];
            for (int i = 0; i < _selectedImages.length; i++) {
              final suffix = _selectedImages.length > 1 ? '_${i + 1}' : '';
              final zipBytes = await _archiveService.createZipFromImage(
                _selectedImages[i].path,
                baseFileName: '$fileName$suffix',
              );
              files.add(MapEntry('$fileName$suffix', zipBytes));
            }
            success = await _fileService.shareMultipleBytes(
              files,
              extension: 'zip',
              shareText: l10n.shareWatermark,
            );
          }

          if (mounted) {
            if (!success) {
              _showRetryShareDialog(() => _generatePdf(share: true));
            }
          }
        } else {
          if (_mergeIntoSingle) {
            final paths = _selectedImages.map((e) => e.path).toList();
            final zipBytes = await _archiveService.createZipFromImages(
              paths,
              baseFileName: fileName,
            );
            await _fileService.saveZip(fileName, zipBytes);
          } else {
            for (int i = 0; i < _selectedImages.length; i++) {
              final suffix = _selectedImages.length > 1 ? '_${i + 1}' : '';
              final zipBytes = await _archiveService.createZipFromImage(
                _selectedImages[i].path,
                baseFileName: '$fileName$suffix',
              );
              await _fileService.saveZip('$fileName$suffix', zipBytes);
            }
          }

          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.zipCreatedSuccess)));
            Navigator.pop(
              context,
              true,
            ); // Return true to indicate success and trigger reload
          }
        }
      }
    } catch (e) {
      if (mounted) {
        _showError(
          _exportType == 'PDF'
              ? l10n.cannotCreatePdf(e)
              : l10n.cannotCreateZip(e),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _cleanupTempPreviewFile() async {
    final file = _tempPreviewFile;
    _tempPreviewFile = null;
    if (file != null) {
      try {
        if (await file.exists()) {
          await file.delete();
          debugPrint("Temporary preview file deleted: ${file.path}");
        }
      } catch (e) {
        debugPrint("Error deleting temp preview file: $e");
      }
    }
  }

  Future<void> _previewPdf() async {
    final l10n = AppLocalizations.of(context);
    if (_selectedImages.isEmpty) {
      _showError(l10n.selectAtLeastOneImage);
      return;
    }

    final fileName = _fileNameController.text.trim().isEmpty
        ? l10n.defaultFileName
        : _fileNameController.text.trim();

    setState(() {
      _isGenerating = true;
      _isPreviewGenerating = true;
    });

    try {
      // Clean up previous temp preview file if any
      await _cleanupTempPreviewFile();

      final paths = _selectedImages.map((e) => e.path).toList();
      final pdfBytes = await _pdfService.createPdfFromImages(paths);
      final tempFile = await _fileService.createTempPdf(fileName, pdfBytes);
      _tempPreviewFile = tempFile;

      final openResult = await OpenFilex.open(tempFile.path);
      if (openResult.type != ResultType.done) {
        debugPrint("OpenFilex preview result: ${openResult.message}");
      }

      if (mounted) {
        _showPreviewModal(tempFile);
      }
    } catch (e) {
      if (mounted) {
        _showError(l10n.cannotCreatePdf(e));
      }
      await _cleanupTempPreviewFile();
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _isPreviewGenerating = false;
        });
      }
    }
  }

  void _showPreviewModal(File tempFile) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.picture_as_pdf,
                    color: Colors.redAccent,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.previewPdfTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.previewTempNotice,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (_tempPreviewFile != null) {
                          OpenFilex.open(_tempPreviewFile!.path);
                        }
                      },
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: Text(l10n.reopenPreview),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close, size: 18),
                      label: Text(l10n.closePreview),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() async {
      await _cleanupTempPreviewFile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.previewClosedCleaned),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _showAddImageModal() {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.addImagesTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.teal.shade500,
                  child: const Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: Text(l10n.takePhotoOptionTitle),
                subtitle: Text(l10n.takePhotoOptionSubtitle),
                onTap: () {
                  Navigator.pop(context);
                  _captureFromCamera();
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(Icons.photo_library, color: Colors.white),
                ),
                title: Text(l10n.galleryOptionTitle),
                subtitle: Text(l10n.galleryOptionSubtitle),
                onTap: () {
                  Navigator.pop(context);
                  _pickImages();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmClearAll() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearAllConfirmTitle),
        content: Text(l10n.clearAllConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _selectedImages.clear();
              });
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.clearAll),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appLegacyUiNotifier,
      builder: (context, isLegacyUi, _) {
        if (isLegacyUi) {
          return LegacyConversionView(
            selectedImages: _selectedImages,
            isGenerating: _isGenerating,
            isPreviewGenerating: _isPreviewGenerating,
            exportType: _exportType,
            mergeIntoSingle: _mergeIntoSingle,
            fileNameController: _fileNameController,
            onFileNameChanged: (_) => setState(() {}),
            onClearFileName: () {
              _fileNameController.clear();
              setState(() {});
            },
            onExportTypeChanged: (value) => setState(() {
              _exportType = value;
            }),
            onMergeChanged: (value) => setState(() {
              _mergeIntoSingle = value;
            }),
            onCaptureFromCamera: _captureFromCamera,
            onPickImages: _pickImages,
            onShowAddImageModal: _showAddImageModal,
            onConfirmClearAll: _confirmClearAll,
            onRemoveImage: _removeImage,
            onReorderImages: _reorderImages,
            onTapImage: _showReorderModal,
            onPreviewPdf: _previewPdf,
            onSaveToDisk: () => _generatePdf(share: false),
            onShare: () => _generatePdf(share: true),
          );
        }

        return ModernConversionView(
          selectedImages: _selectedImages,
          isGenerating: _isGenerating,
          isPreviewGenerating: _isPreviewGenerating,
          exportType: _exportType,
          mergeIntoSingle: _mergeIntoSingle,
          fileNameController: _fileNameController,
          onFileNameChanged: (_) => setState(() {}),
          onClearFileName: () {
            _fileNameController.clear();
            setState(() {});
          },
          onExportTypeChanged: (value) => setState(() {
            _exportType = value;
          }),
          onMergeChanged: (value) => setState(() {
            _mergeIntoSingle = value;
          }),
          onCaptureFromCamera: _captureFromCamera,
          onPickImages: _pickImages,
          onShowAddImageModal: _showAddImageModal,
          onConfirmClearAll: _confirmClearAll,
          onRemoveImage: _removeImage,
          onReorderImages: _reorderImages,
          onTapImage: _showReorderModal,
          onPreviewPdf: _previewPdf,
          onSaveToDisk: () => _generatePdf(share: false),
          onShare: () => _generatePdf(share: true),
        );
      },
    );
  }
}
