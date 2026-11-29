import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';
import '../../models/pdf_file.dart';
import '../../theme/app_theme.dart';

/// Express Family-Friendly Home view designed for high contrast, clear labels,
/// and 1-tap access to Camera, Gallery, and document actions.
class ModernHomeView extends StatelessWidget {
  final String version;
  final bool isSimpleMode;
  final bool isLoading;
  final List<PdfFile> pdfFiles;
  final Widget overflowMenu;
  final Future<void> Function() onRefresh;
  final VoidCallback onTakePhoto;
  final VoidCallback onPickGallery;
  final VoidCallback onOpenCustomStudio;
  final VoidCallback onImportPdf;
  final VoidCallback onSimpleSelectImages;
  final void Function(PdfFile file) onOpenFile;
  final Future<void> Function(PdfFile file) onShareFile;
  final void Function(PdfFile file) onDeleteFile;
  final String Function(int bytes) formatSize;

  const ModernHomeView({
    super.key,
    required this.version,
    required this.isSimpleMode,
    required this.isLoading,
    required this.pdfFiles,
    required this.overflowMenu,
    required this.onRefresh,
    required this.onTakePhoto,
    required this.onPickGallery,
    required this.onOpenCustomStudio,
    required this.onImportPdf,
    required this.onSimpleSelectImages,
    required this.onOpenFile,
    required this.onShareFile,
    required this.onDeleteFile,
    required this.formatSize,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/icon.png',
                width: 40,
                height: 40,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.appTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (version.isNotEmpty || isSimpleMode)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (version.isNotEmpty)
                          Text(
                            'v$version',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: palette.mutedText,
                            ),
                          ),
                        if (version.isNotEmpty && isSimpleMode)
                          const SizedBox(width: 8),
                        if (isSimpleMode)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l10n.simpleMode,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.only(right: 8),
        actions: [
          Container(
            decoration: BoxDecoration(
              color: palette.subtleSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.cardBorder),
            ),
            child: overflowMenu,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            if (isSimpleMode)
              _buildSimpleModeHero(context, l10n, theme)
            else
              _buildStandardActionHub(context, l10n, palette),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.yourDocumentsCount(pdfFiles.length),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onRefresh,
                  tooltip: l10n.refresh,
                  icon: const Icon(Icons.refresh, size: 22),
                  style: IconButton.styleFrom(
                    backgroundColor: palette.subtleSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: palette.cardBorder),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (pdfFiles.isEmpty)
              _buildEmptyCard(context, l10n, palette)
            else
              ...pdfFiles.map(
                (file) => _ModernDocumentCard(
                  file: file,
                  l10n: l10n,
                  palette: palette,
                  formattedSize: formatSize(file.size),
                  onOpen: () => onOpenFile(file),
                  onShare: () => onShareFile(file),
                  onDelete: () => onDeleteFile(file),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleModeHero(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return Material(
      color: theme.colorScheme.primary,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onSimpleSelectImages,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(45),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_photo_alternate,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.simpleCreatePdf,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.simpleCreatePdfSubtitle,
                      style: TextStyle(
                        color: Colors.white.withAlpha(235),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStandardActionHub(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette palette,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.startCreatingSection,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: palette.mutedText,
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _HeroActionTile(
                  icon: Icons.camera_alt,
                  title: l10n.takePhoto,
                  subtitle: l10n.takePhotoTileSubtitle,
                  accentColor: palette.cameraAccent,
                  surfaceColor: palette.cameraSurface,
                  borderColor: palette.cameraBorder,
                  onTap: onTakePhoto,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroActionTile(
                  icon: Icons.photo_library,
                  title: l10n.chooseFromGallery,
                  subtitle: l10n.pickPhotosTileSubtitle,
                  accentColor: palette.galleryAccent,
                  surfaceColor: palette.gallerySurface,
                  borderColor: palette.galleryBorder,
                  onTap: onPickGallery,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onOpenCustomStudio,
                icon: const Icon(Icons.add, size: 22),
                label: Text(
                  l10n.createPdf,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onImportPdf,
                icon: const Icon(Icons.file_open, size: 20),
                label: Text(
                  l10n.importPdfShort,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyCard(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette palette,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.subtleSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.picture_as_pdf_outlined,
                size: 44,
                color: palette.mutedText,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.emptyModernTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isSimpleMode ? l10n.emptyModernSimpleHint : l10n.emptyModernHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                color: palette.mutedText,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color surfaceColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _HeroActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.surfaceColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppPalette.of(context).mutedText,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModernDocumentCard extends StatelessWidget {
  final PdfFile file;
  final AppLocalizations l10n;
  final AppPalette palette;
  final String formattedSize;
  final VoidCallback onOpen;
  final Future<void> Function() onShare;
  final VoidCallback onDelete;

  const _ModernDocumentCard({
    required this.file,
    required this.l10n,
    required this.palette,
    required this.formattedSize,
    required this.onOpen,
    required this.onShare,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isZip = file.name.toLowerCase().endsWith('.zip');
    final badgeSurface = isZip ? palette.zipSurface : palette.gallerySurface;
    final badgeAccent = isZip ? palette.zipAccent : palette.galleryAccent;
    final formattedDate = DateFormat(
      'MMM d, yyyy HH:mm',
      l10n.locale.toString(),
    ).format(file.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          InkWell(
            onTap: onOpen,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: badgeSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isZip ? Icons.folder_zip : Icons.picture_as_pdf,
                      color: badgeAccent,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '$formattedDate • $formattedSize',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: palette.mutedText,
                              ),
                            ),
                            if (file.isImported)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.subtleSurface,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: palette.cardBorder),
                                ),
                                child: Text(
                                  l10n.importedBadge,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: palette.mutedText,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: palette.cardBorder),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new, size: 19),
                  label: Text(l10n.openFile),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    backgroundColor: palette.subtleSurface,
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onShare,
                  icon: const Icon(Icons.share, size: 19),
                  label: Text(l10n.share),
                  style: TextButton.styleFrom(
                    foregroundColor: palette.shareAccent,
                    backgroundColor: palette.shareSurface,
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, size: 19),
                  label: Text(l10n.delete),
                  style: TextButton.styleFrom(
                    foregroundColor: palette.dangerAccent,
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
