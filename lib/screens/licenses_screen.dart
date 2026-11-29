import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Direct package dependencies declared in pubspec.yaml.
const Set<String> kDirectDependencyPackages = {
  'archive',
  'cupertino_icons',
  'flutter',
  'flutter_localizations',
  'flutter_sharing_intent',
  'image_picker',
  'intl',
  'open_filex',
  'package_info_plus',
  'path',
  'path_provider',
  'pdf',
  'share_plus',
  'url_launcher',
};

const String _appMitLicenseText = '''MIT License

Copyright (c) 2026 Jittipon Pannak

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.''';

class _PackageLicenseGroup {
  final String packageName;
  final List<LicenseEntry> entries;
  final bool isDirect;

  const _PackageLicenseGroup({
    required this.packageName,
    required this.entries,
    required this.isDirect,
  });
}

/// Displays the application's own license alongside all third-party libraries
/// and dependencies collected from Flutter's [LicenseRegistry].
class LicensesScreen extends StatefulWidget {
  final String version;
  final Stream<LicenseEntry> Function()? licensesStreamFactory;

  const LicensesScreen({
    super.key,
    this.version = '',
    this.licensesStreamFactory,
  });

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<_PackageLicenseGroup> _packages = [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _directOnly = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadLicenses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLicenses() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final stream =
          widget.licensesStreamFactory?.call() ?? LicenseRegistry.licenses;
      final grouped = <String, List<LicenseEntry>>{};

      await for (final entry in stream) {
        for (final packageName in entry.packages) {
          grouped.putIfAbsent(packageName, () => []).add(entry);
        }
      }

      final sortedNames = grouped.keys.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

      final packages = sortedNames
          .map(
            (name) => _PackageLicenseGroup(
              packageName: name,
              entries: grouped[name]!,
              isDirect: kDirectDependencyPackages.contains(name),
            ),
          )
          .toList();

      if (mounted) {
        setState(() {
          _packages = packages;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    }
  }

  List<_PackageLicenseGroup> get _filteredPackages {
    final query = _searchQuery.trim().toLowerCase();
    return _packages.where((group) {
      if (_directOnly && !group.isDirect) return false;
      if (query.isNotEmpty &&
          !group.packageName.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  void _openAppLicense(AppLocalizations l10n) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PackageLicenseDetailScreen(
          packageName: l10n.appTitle,
          entries: [
            LicenseEntryWithLineBreaks([l10n.appTitle], _appMitLicenseText),
          ],
          subtitle: widget.version.isNotEmpty ? 'v${widget.version}' : null,
        ),
      ),
    );
  }

  void _openPackageLicense(_PackageLicenseGroup group) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PackageLicenseDetailScreen(
          packageName: group.packageName,
          entries: group.entries,
          isDirect: group.isDirect,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final filtered = _filteredPackages;
    final hasDirectPackages = _packages.any((p) => p.isDirect);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.openSourceLicenses),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAppLicenseCard(l10n, theme, palette),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: l10n.searchDependencies,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: l10n.clear,
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.librariesUsedCount(filtered.length),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: palette.mutedText,
                        ),
                      ),
                    ),
                    if (hasDirectPackages) ...[
                      ChoiceChip(
                        label: Text(l10n.allLibraries),
                        selected: !_directOnly,
                        onSelected: (selected) {
                          if (selected) setState(() => _directOnly = false);
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(l10n.directDependencies),
                        selected: _directOnly,
                        onSelected: (selected) {
                          if (selected) setState(() => _directOnly = true);
                        },
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildPackageList(l10n, theme, palette, filtered),
          ),
        ],
      ),
    );
  }

  Widget _buildAppLicenseCard(
    AppLocalizations l10n,
    ThemeData theme,
    AppPalette palette,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openAppLicense(l10n),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/icon.png',
                  width: 44,
                  height: 44,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.appTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (widget.version.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            'v${widget.version}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.mutedText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.appLicenseSummary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: palette.mutedText),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPackageList(
    AppLocalizations l10n,
    ThemeData theme,
    AppPalette palette,
    List<_PackageLicenseGroup> filtered,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: palette.dangerAccent),
              const SizedBox(height: 12),
              Text(
                l10n.failedToLoadLicenses,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _loadLicenses,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (_packages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.noLicensesAvailable,
            style: theme.textTheme.bodyLarge?.copyWith(color: palette.mutedText),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.noMatchingLibraries,
            style: theme.textTheme.bodyLarge?.copyWith(color: palette.mutedText),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final group = filtered[index];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.subtleSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.extension_outlined,
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    group.packageName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (group.isDirect) ...[
                  const SizedBox(width: 8),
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
                      l10n.directDependencyBadge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Text(
              l10n.licenseEntriesCount(group.entries.length),
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.mutedText,
              ),
            ),
            trailing: Icon(Icons.chevron_right, color: palette.mutedText),
            onTap: () => _openPackageLicense(group),
          ),
        );
      },
    );
  }
}

/// Shows the full license text(s) for a specific library or package.
class PackageLicenseDetailScreen extends StatelessWidget {
  final String packageName;
  final List<LicenseEntry> entries;
  final bool isDirect;
  final String? subtitle;

  const PackageLicenseDetailScreen({
    super.key,
    required this.packageName,
    required this.entries,
    this.isDirect = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(packageName),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Row(
              children: [
                Expanded(
                  child: Text(
                    subtitle ?? l10n.licenseEntriesCount(entries.length),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: palette.mutedText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isDirect)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.directDependencyBadge,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            );
          }

          final entry = entries[index - 1];
          final paragraphs = entry.paragraphs.toList();

          return Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < paragraphs.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _buildParagraph(paragraphs[i], theme),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildParagraph(LicenseParagraph paragraph, ThemeData theme) {
    final style = theme.textTheme.bodyMedium?.copyWith(
      height: 1.5,
      fontFamily: 'monospace',
      fontSize: 13,
    );

    if (paragraph.indent == LicenseParagraph.centeredIndent) {
      return SelectableText(
        paragraph.text,
        textAlign: TextAlign.center,
        style: style?.copyWith(fontWeight: FontWeight.bold),
      );
    }

    return Padding(
      padding: EdgeInsets.only(left: 16.0 * paragraph.indent),
      child: SelectableText(
        paragraph.text,
        style: style,
      ),
    );
  }
}
