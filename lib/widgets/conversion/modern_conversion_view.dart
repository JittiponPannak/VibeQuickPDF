import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Express Family-Friendly Conversion workspace with one-tap settings pills,
/// large 2-column photo cards with direct reorder/remove buttons, and a clear
/// output summary + Save/Share dock.
class ModernConversionView extends StatelessWidget {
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

  const ModernConversionView({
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
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final isZip = exportType == 'ZIP';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isZip ? l10n.createZip : l10n.createPdf,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          if (!isGenerating && selectedImages.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: onConfirmClearAll,
                icon: const Icon(Icons.delete_sweep_outlined, size: 20),
                label: Text(l10n.clear),
                style: TextButton.styleFrom(
                  foregroundColor: palette.dangerAccent,
                  textStyle: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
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
                        : (isZip ? l10n.generatingZipWait : l10n.generatingPdfWait),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                _buildCompactSettingsCard(context, l10n, palette, isZip),
                Expanded(
                  child: selectedImages.isEmpty
                      ? _buildEmptyState(context, l10n, theme, palette)
                      : _buildImagesGrid(context, l10n, theme, palette),
                ),
              ],
            ),
      bottomNavigationBar: (!isGenerating && selectedImages.isNotEmpty)
          ? _buildBottomDock(context, l10n, theme, palette, isZip)
          : null,
    );
  }

  Widget _buildCompactSettingsCard(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette palette,
    bool isZip,
  ) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: fileNameController,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                labelText: isZip ? l10n.zipFileNameLabel : l10n.fileNameLabel,
                hintText: l10n.defaultFileName,
                isDense: true,
                prefixIcon: Icon(
                  isZip ? Icons.folder_zip_outlined : Icons.description,
                ),
                suffixIcon: fileNameController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 22),
                        onPressed: onClearFileName,
                      )
                    : null,
              ),
              onChanged: onFileNameChanged,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: _SegmentedPair<String>(
                    leftValue: 'PDF',
                    leftLabel: 'PDF',
                    leftIcon: Icons.picture_as_pdf,
                    leftActiveColor: palette.galleryAccent,
                    leftActiveSurface: palette.gallerySurface,
                    rightValue: 'ZIP',
                    rightLabel: 'ZIP',
                    rightIcon: Icons.folder_zip,
                    rightActiveColor: palette.zipAccent,
                    rightActiveSurface: palette.zipSurface,
                    selectedValue: exportType,
                    onSelected: onExportTypeChanged,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 6,
                  child: _SegmentedPair<bool>(
                    leftValue: true,
                    leftLabel: l10n.combineOneFile,
                    leftActiveColor: Theme.of(context).colorScheme.primary,
                    leftActiveSurface:
                        Theme.of(context).colorScheme.primaryContainer,
                    rightValue: false,
                    rightLabel: l10n.separateFiles,
                    rightActiveColor: Theme.of(context).colorScheme.primary,
                    rightActiveSurface:
                        Theme.of(context).colorScheme.primaryContainer,
                    selectedValue: mergeIntoSingle,
                    onSelected: onMergeChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    AppPalette palette,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_photo_alternate_outlined,
                size: 64,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.emptyStateHubTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.emptyStateHubSubtitle,
              style: TextStyle(
                color: palette.mutedText,
                fontSize: 15,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: onCaptureFromCamera,
                      icon: const Icon(Icons.camera_alt, size: 24),
                      label: Text(l10n.takePhoto),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.cameraAccent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: onPickImages,
                      icon: const Icon(Icons.photo_library, size: 24),
                      label: Text(l10n.chooseFromGallery),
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

  Widget _buildImagesGrid(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    AppPalette palette,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.selectedImagesCount(selectedImages.length),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onCaptureFromCamera,
                icon: const Icon(Icons.camera_alt, size: 18),
                label: Text(l10n.takePhoto),
                style: TextButton.styleFrom(
                  foregroundColor: palette.cameraAccent,
                  backgroundColor: palette.cameraSurface,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onPickImages,
                icon: const Icon(Icons.photo_library, size: 18),
                label: Text(l10n.chooseFromGallery),
                style: TextButton.styleFrom(
                  foregroundColor: palette.galleryAccent,
                  backgroundColor: palette.gallerySurface,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: selectedImages.length + 1,
            itemBuilder: (context, index) {
              if (index == selectedImages.length) {
                return _buildAddMoreTile(context, l10n, theme, palette);
              }
              return _buildPhotoCard(context, l10n, theme, palette, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddMoreTile(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    AppPalette palette,
  ) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) =>
          details.data != selectedImages.length - 1,
      onAcceptWithDetails: (details) {
        onReorderImages(details.data, selectedImages.length - 1);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        return Material(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onShowAddImageModal,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isHovered
                      ? theme.colorScheme.primary
                      : palette.cardBorder,
                  width: isHovered ? 2.5 : 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      color: theme.colorScheme.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.addMorePhotosTile,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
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

  Widget _buildPhotoCard(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    AppPalette palette,
    int index,
  ) {
    final image = selectedImages[index];
    final canMoveLeft = index > 0;
    final canMoveRight = index < selectedImages.length - 1;

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) => onReorderImages(details.data, index),
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        return LongPressDraggable<int>(
          data: index,
          delay: const Duration(milliseconds: 150),
          feedback: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            color: Colors.transparent,
            child: SizedBox(
              width: 140,
              height: 165,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(image.path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: palette.subtleSurface,
                        child: const Icon(Icons.image, size: 40),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.primary,
                          width: 3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.3,
            child: Container(
              decoration: BoxDecoration(
                color: palette.subtleSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.cardBorder, width: 1.5),
              ),
              child: const Center(child: Icon(Icons.swap_horiz, size: 32)),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    isHovered ? theme.colorScheme.primary : palette.cardBorder,
                width: isHovered ? 2.5 : 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Column(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => onTapImage(index),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(
                            File(image.path),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: palette.subtleSurface,
                              child: Icon(
                                Icons.image_outlined,
                                size: 42,
                                color: palette.mutedText,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xDD111827),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.pageNumber(index + 1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: palette.cardBorder),
                  Container(
                    height: 44,
                    color: palette.subtleSurface,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: l10n.movePrevious,
                          icon: const Icon(Icons.arrow_back, size: 20),
                          onPressed: canMoveLeft
                              ? () => onReorderImages(index, index - 1)
                              : null,
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          tooltip: l10n.moveNext,
                          icon: const Icon(Icons.arrow_forward, size: 20),
                          onPressed: canMoveRight
                              ? () => onReorderImages(index, index + 1)
                              : null,
                          visualDensity: VisualDensity.compact,
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: l10n.delete,
                          icon: Icon(
                            Icons.delete_outline,
                            size: 21,
                            color: palette.dangerAccent,
                          ),
                          onPressed: () => onRemoveImage(index),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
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

  Widget _buildBottomDock(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    AppPalette palette,
    bool isZip,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: palette.cardBorder, width: 1.5)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.outputSummary(
                        selectedImages.length,
                        exportType,
                        mergeIntoSingle,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: palette.mutedText,
                      ),
                    ),
                  ),
                  if (!isZip)
                    OutlinedButton.icon(
                      onPressed: onPreviewPdf,
                      icon: const Icon(Icons.visibility_outlined, size: 19),
                      label: Text(l10n.previewPdf),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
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
                          overflow: TextOverflow.ellipsis,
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
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.shareAccent,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentedPair<T> extends StatelessWidget {
  final T leftValue;
  final String leftLabel;
  final IconData? leftIcon;
  final Color leftActiveColor;
  final Color leftActiveSurface;
  final T rightValue;
  final String rightLabel;
  final IconData? rightIcon;
  final Color rightActiveColor;
  final Color rightActiveSurface;
  final T selectedValue;
  final ValueChanged<T> onSelected;

  const _SegmentedPair({
    required this.leftValue,
    required this.leftLabel,
    this.leftIcon,
    required this.leftActiveColor,
    required this.leftActiveSurface,
    required this.rightValue,
    required this.rightLabel,
    this.rightIcon,
    required this.rightActiveColor,
    required this.rightActiveSurface,
    required this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.subtleSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: leftLabel,
              icon: leftIcon,
              isSelected: selectedValue == leftValue,
              activeColor: leftActiveColor,
              activeSurface: leftActiveSurface,
              onTap: () => onSelected(leftValue),
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: _SegmentButton(
              label: rightLabel,
              icon: rightIcon,
              isSelected: selectedValue == rightValue,
              activeColor: rightActiveColor,
              activeSurface: rightActiveSurface,
              onTap: () => onSelected(rightValue),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final Color activeColor;
  final Color activeSurface;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.activeColor,
    required this.activeSurface,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: isSelected ? activeSurface : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: isSelected
                ? Border.all(color: activeColor.withAlpha(140), width: 1.2)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? activeColor : palette.mutedText,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected ? activeColor : palette.mutedText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
