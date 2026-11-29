import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';
import '../../models/pdf_file.dart';

/// Preserves the exact v1.4.0 Home screen layout when Legacy UI mode is enabled.
class LegacyHomeView extends StatelessWidget {
  final String version;
  final bool isSimpleMode;
  final bool isLoading;
  final List<PdfFile> pdfFiles;
  final Widget overflowMenu;
  final VoidCallback onSimpleSelectImages;
  final VoidCallback onOpenConversion;
  final void Function(PdfFile file) onOpenFile;
  final Future<void> Function(PdfFile file) onShareFile;
  final void Function(PdfFile file) onDeleteFile;
  final String Function(int bytes) formatSize;

  const LegacyHomeView({
    super.key,
    required this.version,
    required this.isSimpleMode,
    required this.isLoading,
    required this.pdfFiles,
    required this.overflowMenu,
    required this.onSimpleSelectImages,
    required this.onOpenConversion,
    required this.onOpenFile,
    required this.onShareFile,
    required this.onDeleteFile,
    required this.formatSize,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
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
                if (version.isNotEmpty || isSimpleMode)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (version.isNotEmpty)
                        Text(
                          'v$version',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      if (version.isNotEmpty && isSimpleMode)
                        const SizedBox(width: 6),
                      if (isSimpleMode)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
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
        actions: [overflowMenu],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : pdfFiles.isEmpty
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
                  itemCount: pdfFiles.length,
                  itemBuilder: (context, index) {
                    final file = pdfFiles[index];
                    final isZip = file.name.toLowerCase().endsWith('.zip');
                    final subtitleParts = [
                      DateFormat(
                        'MMM d, yyyy HH:mm',
                        l10n.locale.toString(),
                      ).format(file.createdAt),
                      formatSize(file.size),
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
                        onTap: () => onOpenFile(file),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.share, color: Colors.blue),
                              tooltip: l10n.share,
                              onPressed: () => onShareFile(file),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: l10n.delete,
                              onPressed: () => onDeleteFile(file),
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
              onPressed: isSimpleMode ? onSimpleSelectImages : onOpenConversion,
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
    );
  }
}
