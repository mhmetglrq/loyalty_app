import 'package:flutter/widgets.dart';

extension AppLocalizationsX on BuildContext {
  dynamic get l10n => const _FallbackLocalizations();
}

class _FallbackLocalizations {
  const _FallbackLocalizations();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
