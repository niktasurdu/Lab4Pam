import 'dart:ui' show Locale;

import 'package:flutter_bloc/flutter_bloc.dart';

enum AppLanguage {
  en('en', 'English'),
  ro('ro', 'Română'),
  ru('ru', 'Русский');

  const AppLanguage(this.code, this.nativeName);

  final String code;
  final String nativeName;

  Locale get locale => Locale(code);

  /// Limba telefonului, dacă o suportăm; altfel engleza.
  static AppLanguage fromLocale(Locale? locale) => AppLanguage.values.firstWhere(
        (l) => l.code == locale?.languageCode,
        orElse: () => AppLanguage.en,
      );
}

/// Limba curentă a interfeței.
class LanguageCubit extends Cubit<AppLanguage> {
  LanguageCubit(super.initial);

  void change(AppLanguage language) => emit(language);
}
