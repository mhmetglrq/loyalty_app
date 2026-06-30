import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('en'));

  void setLocale(Locale locale) => state = locale;

  void useEnglish() => state = const Locale('en');

  void useTurkish() => state = const Locale('tr');

  void toggle() => state = state.languageCode == 'tr'
      ? const Locale('en')
      : const Locale('tr');
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>(
  (ref) => LocaleNotifier(),
);

const supportedAppLocales = <Locale>[Locale('en'), Locale('tr')];
