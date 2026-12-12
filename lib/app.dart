import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/gen/app_localizations.dart';
import 'state/data.dart';
import 'ui/home.dart';
import 'ui/profile.dart';
import 'ui/theme.dart';

class KinemApp extends ConsumerWidget {
  const KinemApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      themeMode: ThemeMode.dark,
      darkTheme: buildTheme(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Español por defecto; inglés solo si el telefono esta en inglés.
      localeResolutionCallback: (loc, supported) =>
          (loc != null && loc.languageCode == 'en')
              ? const Locale('en')
              : const Locale('es'),
      home: const _Gate(),
    );
  }
}

class _Gate extends ConsumerWidget {
  const _Gate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataProvider);
    return data.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: kMint)),
      ),
      error: (_, __) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(AppLocalizations.of(context).errorGeneric,
                textAlign: TextAlign.center, style: tBody),
          ),
        ),
      ),
      data: (d) => d.profile == null ? const SetupScreen() : const HomeShell(),
    );
  }
}
