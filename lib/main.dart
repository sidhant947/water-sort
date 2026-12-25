import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/data/services/hive_service.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/theme/app_theme.dart';
import 'package:watersort/ui/providers.dart';
import 'package:watersort/ui/features/home/views/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hiveService = HiveService();
  await hiveService.init();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
  ));

  runApp(
    ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(hiveService),
      ],
      child: const WaterSortApp(),
    ),
  );
}

class WaterSortApp extends ConsumerWidget {
  const WaterSortApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = ref.watch(
      homeViewModelProvider.select((state) => state.localeCode),
    );
    final activeTheme = ref.watch(
      homeViewModelProvider.select((state) => state.activeTheme),
    );

    return MaterialApp(
      locale: localeCode != null ? Locale(localeCode) : null,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.forTheme(activeTheme),
      darkTheme: AppTheme.forTheme(activeTheme),
      themeMode: AppColors.isLightTheme(activeTheme)
          ? ThemeMode.light
          : ThemeMode.dark,
      home: const HomeView(),
      debugShowCheckedModeBanner: false,
    );
  }
}
