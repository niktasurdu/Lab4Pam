import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'injection.dart';
import 'presentation/cubits/home/home_cubit.dart';
import 'presentation/l10n/language_cubit.dart';
import 'presentation/screens/main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(HealthApp(
    dependencies: AppDependencies.create(),
    // Limba telefonului (RO / RU / EN); se poate schimba din aplicație.
    initialLanguage: AppLanguage.fromLocale(
        WidgetsBinding.instance.platformDispatcher.locale),
  ));
}

class HealthApp extends StatelessWidget {
  const HealthApp({
    super.key,
    required this.dependencies,
    this.initialLanguage = AppLanguage.en,
  });

  final AppDependencies dependencies;
  final AppLanguage initialLanguage;

  @override
  Widget build(BuildContext context) {
    // Use case-urile sunt furnizate deasupra MaterialApp,
    // deci orice ecran le poate citi cu context.read<...>().
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: dependencies.getHomeFeed),
        RepositoryProvider.value(value: dependencies.getAppointmentDetails),
        RepositoryProvider.value(value: dependencies.bookAppointment),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => LanguageCubit(initialLanguage)),
          BlocProvider(
            create: (_) =>
                HomeCubit(getHomeFeed: dependencies.getHomeFeed)..load(),
          ),
        ],
        child: BlocBuilder<LanguageCubit, AppLanguage>(
          builder: (context, language) => MaterialApp(
            title: 'Health App - Lab 4',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            // Traducerile widget-urilor Material (meniuri, tooltip-uri etc.).
            locale: language.locale,
            supportedLocales: [for (final l in AppLanguage.values) l.locale],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const MainShell(),
          ),
        ),
      ),
    );
  }
}
