import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../l10n/app_localizations.dart';

/// Preserves the exact v1.4.0 Conversion screen layout when Legacy UI mode is enabled.
class LegacyConversionView extends StatelessWidget {
  final List<XFile> selectedImages;
  final bool isGenerating;
  final bool isPreviewGenerating;
  final String exportType;
  final bool mergeIntoSingle;
  final TextEditingController fileNameController;
  final ValueChanged<String> onFileNameChanged;
  final VoidCallback onClearFileName;
  final ValueChanged<String> onExportTypeChanged;
  final ValueChanged<bool> onMergeChanged;
  final VoidCallback onCaptureFromCamera;
  final VoidCallback onPickImages;
  final VoidCallback onShowAddImageModal;
  final VoidCallback onConfirmClearAll;
  final void Function(int index) onRemoveImage;
  final void Function(int oldIndex, int newIndex) onReorderImages;
  final void Function(int index) onTapImage;
  final VoidCallback onPreviewPdf;
  final VoidCallback onSaveToDisk;
  final VoidCallback onShare;

  const LegacyConversionView({
    super.key,
    required this.selectedImages,
    required this.isGenerating,
    required this.isPreviewGenerating,
    required this.exportType,
    required this.mergeIntoSingle,
    required this.fileNameController,
    required this.onFileNameChanged,
    required this.onClearFileName,
    required this.onExportTypeChanged,
    required this.onMergeChanged,
    required this.onCaptureFromCamera,
    required this.onPickImages,
    required this.onShowAddImageModal,
    required this.onConfirmClearAll,
    required this.onRemoveImage,
    required this.onReorderImages,
    required this.onTapImage,
    required this.onPreviewPdf,
    required this.onSaveToDisk,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createPdf),
        actions: [
          if (selectedImages.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.visibility_outlined),
              onPressed: isGenerating ? null : onPreviewPdf,
              tooltip: l10n.previewPdf,
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: onConfirmClearAll,
              tooltip: l10n.clearAll,
            ),
            IconButton(
              icon: const Icon(Icons.camera_alt),
              onPressed: onCaptureFromCamera,
              tooltip: l10n.takePhoto,
            ),
            IconButton(
              icon: const Icon(Icons.add_photo_alternate),
              onPressed: onPickImages,
              tooltip: l10n.chooseFromGallery,
            ),
          ],
        ],
      ),
      body: isGenerating
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    isPreviewGenerating
                        ? l10n.preparingPreviewWait
                        : (exportType == 'PDF'
                            ? l10n.generatingPdfWait
                            : l10n.generatingZipWait),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                _buildSettingsSection(context, l10n),
                const Divider(height: 1),
                Expanded(
                  child: selectedImages.isEmpty
                      ? _buildEmptyState(context, l10n)
                      : _buildImagesGrid(context, l10n),
                ),
              ],
            ),
      bottomNavigationBar: (!isGenerating && selectedImages.isNotEmpty)
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: isGenerating ? null : onPreviewPdf,
                        icon: const Icon(Icons.visibility_outlined, size: 20),
                        label: Text(
                          l10n.previewPdf,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: onSaveToDisk,
                              icon: const Icon(Icons.save_alt, size: 22),
                              label: Text(
                                l10n.saveToDisk,
                                style: const TextStyle(
                                  fontSize: 15,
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: onShare,
                              icon: const Icon(Icons.share, size: 22),
                              label: Text(
                                l10n.share,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.shade700,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildSettingsSection(BuildContext context, AppLocalizations l10n) {
    final isZip = exportType == 'ZIP';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDark
              ? Theme.of(context).colorScheme.outlineVariant
              : Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: fileNameController,
              decoration: InputDecoration(
                labelText: isZip ? l10n.zipFileNameLabel : l10n.fileNameLabel,
                hintText: l10n.defaultFileName,
                isDense: true,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(
                  isZip ? Icons.folder_zip_outlined : Icons.description,
                ),
                suffixIcon: fileNameController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: onClearFileName,
                      )
                    : null,
              ),
              onChanged: onFileNameChanged,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: exportType,
              decoration: InputDecoration(
                labelText: l10n.exportFormatLabel,
                isDense: true,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(
                  isZip ? Icons.folder_zip : Icons.picture_as_pdf,
                  color: isZip ? Colors.amber.shade800 : Colors.redAccent,
                ),
              ),
              items: const [
                DropdownMenuItem<String>(value: 'PDF', child: Text('PDF')),
                DropdownMenuItem<String>(value: 'ZIP', child: Text('ZIP')),
              ],
              onChanged: (String? value) {
                if (value != null && value != exportType) {
                  onExportTypeChanged(value);
                }
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                isZip ? l10n.mergeSingleZipTitle : l10n.mergeSingleTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              subtitle: Text(
                isZip
                    ? (mergeIntoSingle
                        ? l10n.mergeSingleZipSubtitle(selectedImages.length)
                        : l10n.splitZipSubtitle(selectedImages.length))
                    : (mergeIntoSingle
                        ? l10n.mergeSingleSubtitle(selectedImages.length)
                        : l10n.splitSubtitle(selectedImages.length)),
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                ),
              ),
              value: mergeIntoSingle,
              onChanged: onMergeChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withAlpha(50),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_photo_alternate_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.emptyStateHubTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.emptyStateHubSubtitle,
              style: TextStyle(
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: onCaptureFromCamera,
                      icon: const Icon(Icons.camera_alt),
                      label: Text(
                        l10n.takePhoto,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal.shade600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: onPickImages,
                      icon: const Icon(Icons.photo_library),
                      label: Text(
                        l10n.chooseFromGallery,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagesGrid(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.selectedImagesCount(selectedImages.length),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.swap_horiz,
                        size: 14,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.reorderHint,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: onShowAddImageModal,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.addPhotoTile),
                  ),
                  TextButton(
                    onPressed: onConfirmClearAll,
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: Text(l10n.clear),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.85,
            ),
            itemCount: selectedImages.length + 1,
            itemBuilder: (context, index) {
              if (index == selectedImages.length) {
                return DragTarget<int>(
                  onWillAcceptWithDetails: (details) =>
                      details.data != selectedImages.length - 1,
                  onAcceptWithDetails: (details) {
                    onReorderImages(details.data, selectedImages.length - 1);
                  },
                  builder: (context, candidateData, rejectedData) {
                    final isHovered = candidateData.isNotEmpty;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: isHovered
                            ? Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 2.5,
                              )
                            : null,
                      ),
                      child: InkWell(
                        onTap: onShowAddImageModal,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Theme.of(context).colorScheme.outlineVariant
                                  : Colors.grey.shade400,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            color: Theme.of(context).brightness ==
                                    Brightness.dark
                                ? Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHigh
                                : Colors.grey.shade100,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                color: Theme.of(context).colorScheme.primary,
                                size: 32,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.addPhotoTile,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }

              final image = selectedImages[index];
              return DragTarget<int>(
                onWillAcceptWithDetails: (details) => details.data != index,
                onAcceptWithDetails: (details) {
                  onReorderImages(details.data, index);
                },
                builder: (context, candidateData, rejectedData) {
                  final isHovered = candidateData.isNotEmpty;
                  return LongPressDraggable<int>(
                    data: index,
                    delay: const Duration(milliseconds: 150),
                    feedback: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.transparent,
                      child: SizedBox(
                        width: 100,
                        height: 115,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(image.path),
                                fit: BoxFit.cover,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 2.5,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 4,
                              left: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.25,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                              : Colors.grey.shade300,
                          child: const Center(
                            child: Icon(
                              Icons.swap_horiz,
                              color: Colors.grey,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: isHovered
                            ? Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 3,
                              )
                            : null,
                      ),
                      child: InkWell(
                        onTap: () => onTapImage(index),
                        borderRadius: BorderRadius.circular(12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(image.path),
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                height: 36,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.black54,
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () => onRemoveImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black45,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 4,
                                left: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black87,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.drag_indicator,
                                        color: Colors.white70,
                                        size: 12,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
