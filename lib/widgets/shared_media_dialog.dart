import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

enum SharedMediaAction { append, createNew, quickPdf, saveToDisk }

Future<SharedMediaAction?> showSharedMediaApplicationDialog({
  required BuildContext context,
  required int count,
  bool isSimpleMode = false,
  bool isLegacyUi = false,
}) {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final palette = AppPalette.of(context);

  return showModalBottomSheet<SharedMediaAction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: theme.colorScheme.surface,
    elevation: 8,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.share_outlined,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.sharedMediaTitle,
                          style: TextStyle(
                            fontSize: isLegacyUi ? 18 : 19.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.sharedMediaQuestion(count),
                          style: TextStyle(
                            fontSize: isLegacyUi ? 13 : 14.5,
                            color: isLegacyUi
                                ? Colors.grey.shade600
                                : palette.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (isSimpleMode) ...[
                // Option 1: Quickly create and share the PDF (Quick PDF)
                _SharedMediaOptionCard(
                  title: l10n.quickPdfShareTitle,
                  subtitle: l10n.quickPdfSimpleSubtitle,
                  icon: Icons.bolt,
                  isLegacyUi: isLegacyUi,
                  borderColor: Colors.amber.shade700.withAlpha(90),
                  backgroundColor: isDark
                      ? Colors.amber.shade900.withAlpha(40)
                      : Colors.amber.shade50.withAlpha(120),
                  iconBackgroundColor: isDark
                      ? Colors.amber.shade900.withAlpha(120)
                      : Colors.amber.shade100,
                  accentColor: isDark
                      ? Colors.amber.shade300
                      : Colors.amber.shade800,
                  titleColor: isDark
                      ? Colors.amber.shade200
                      : Colors.amber.shade900,
                  onTap: () =>
                      Navigator.pop(context, SharedMediaAction.quickPdf),
                ),
                const SizedBox(height: 12),
                // Option 2: Convert to PDF and save to disk
                _SharedMediaOptionCard(
                  title: l10n.convertAndSaveTitle,
                  subtitle: l10n.convertAndSaveSubtitle,
                  icon: Icons.save_alt,
                  isLegacyUi: isLegacyUi,
                  borderColor: theme.colorScheme.primary.withAlpha(80),
                  backgroundColor: theme.colorScheme.primaryContainer.withAlpha(
                    isLegacyUi ? 50 : 120,
                  ),
                  iconBackgroundColor: theme.colorScheme.primaryContainer,
                  accentColor: theme.colorScheme.primary,
                  titleColor: theme.colorScheme.primary,
                  onTap: () =>
                      Navigator.pop(context, SharedMediaAction.saveToDisk),
                ),
              ] else ...[
                // Option 1: Append to current list
                _SharedMediaOptionCard(
                  title: l10n.appendCurrentList,
                  subtitle: l10n.appendCurrentListSubtitle,
                  icon: Icons.playlist_add,
                  isLegacyUi: isLegacyUi,
                  borderColor: isLegacyUi
                      ? theme.colorScheme.outlineVariant.withAlpha(120)
                      : palette.cameraBorder,
                  backgroundColor: isLegacyUi
                      ? theme.colorScheme.surfaceContainerHighest.withAlpha(40)
                      : palette.cameraSurface,
                  iconBackgroundColor: isLegacyUi
                      ? (isDark
                          ? Colors.teal.shade900.withAlpha(120)
                          : Colors.teal.shade50)
                      : palette.cameraAccent,
                  accentColor: isLegacyUi
                      ? (isDark ? Colors.teal.shade300 : Colors.teal.shade700)
                      : Colors.white,
                  chevronColor: isLegacyUi
                      ? (isDark ? Colors.grey.shade400 : Colors.grey)
                      : palette.cameraAccent,
                  onTap: () => Navigator.pop(context, SharedMediaAction.append),
                ),
                const SizedBox(height: 12),
                // Option 2: Create new list and insert as first element
                _SharedMediaOptionCard(
                  title: l10n.createNewListFirst,
                  subtitle: l10n.createNewListFirstSubtitle,
                  icon: Icons.post_add,
                  isLegacyUi: isLegacyUi,
                  borderColor: theme.colorScheme.primary.withAlpha(80),
                  backgroundColor: theme.colorScheme.primaryContainer.withAlpha(
                    isLegacyUi ? 50 : 120,
                  ),
                  iconBackgroundColor: theme.colorScheme.primaryContainer,
                  accentColor: theme.colorScheme.primary,
                  titleColor: theme.colorScheme.primary,
                  onTap: () =>
                      Navigator.pop(context, SharedMediaAction.createNew),
                ),
                const SizedBox(height: 12),
                // Option 3: Quickly create and share the PDF (Quick PDF)
                _SharedMediaOptionCard(
                  title: l10n.quickPdfShareTitle,
                  subtitle: l10n.quickPdfShareSubtitle,
                  icon: Icons.bolt,
                  isLegacyUi: isLegacyUi,
                  borderColor: Colors.amber.shade700.withAlpha(90),
                  backgroundColor: isDark
                      ? Colors.amber.shade900.withAlpha(40)
                      : Colors.amber.shade50.withAlpha(120),
                  iconBackgroundColor: isDark
                      ? Colors.amber.shade900.withAlpha(120)
                      : Colors.amber.shade100,
                  accentColor: isDark
                      ? Colors.amber.shade300
                      : Colors.amber.shade800,
                  titleColor: isDark
                      ? Colors.amber.shade200
                      : Colors.amber.shade900,
                  onTap: () =>
                      Navigator.pop(context, SharedMediaAction.quickPdf),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    l10n.cancel,
                    style: TextStyle(
                      color: isDark
                          ? Colors.grey.shade300
                          : Colors.grey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SharedMediaOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isLegacyUi;
  final Color borderColor;
  final Color backgroundColor;
  final Color iconBackgroundColor;
  final Color accentColor;
  final Color? titleColor;
  final Color? chevronColor;
  final VoidCallback onTap;

  const _SharedMediaOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isLegacyUi,
    required this.borderColor,
    required this.backgroundColor,
    required this.iconBackgroundColor,
    required this.accentColor,
    this.titleColor,
    this.chevronColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isLegacyUi ? 14 : 16,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: isLegacyUi ? 1.0 : 1.5,
          ),
          color: backgroundColor,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isLegacyUi ? 8 : 10),
              decoration: BoxDecoration(
                color: iconBackgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: accentColor,
                size: isLegacyUi ? 22 : 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isLegacyUi ? 15 : 16,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isLegacyUi ? 12 : 13.5,
                      color: isLegacyUi
                          ? (isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600)
                          : palette.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: chevronColor ?? accentColor),
          ],
        ),
      ),
    );
  }
}
