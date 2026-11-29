import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Global notifier for switching application theme mode at runtime.
final ValueNotifier<ThemeMode> appThemeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.system);

/// Global notifier for switching between Standard Mode and Simple Mode.
final ValueNotifier<bool> appSimpleModeNotifier = ValueNotifier<bool>(false);

/// Global notifier for switching between the overhauled UI and the Legacy v1.4.0 UI.
final ValueNotifier<bool> appLegacyUiNotifier = ValueNotifier<bool>(false);

void main() {
  runApp(const VibeQuickPdfApp());
}

class VibeQuickPdfApp extends StatelessWidget {
  const VibeQuickPdfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        appLocaleNotifier,
        appThemeModeNotifier,
        appLegacyUiNotifier,
      ]),
      builder: (context, child) {
        final isLegacyUi = appLegacyUiNotifier.value;
        return MaterialApp(
          title: 'VibeQuickPDF',
          debugShowCheckedModeBanner: false,
          locale: appLocaleNotifier.value,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: isLegacyUi ? buildLegacyLightTheme() : buildModernLightTheme(),
          darkTheme:
              isLegacyUi ? buildLegacyDarkTheme() : buildModernDarkTheme(),
          themeMode: appThemeModeNotifier.value,
          home: const HomeScreen(),
        );
      },
    );
  }
}
