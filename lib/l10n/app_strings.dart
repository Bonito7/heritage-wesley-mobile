import 'package:flutter/widgets.dart';

import 'catalog.dart';

/// Langue de l'appareil, avec repli français si le code n'est pas pris en charge.
class AppStrings {
  static const fallback = 'fr';

  static String resolve(Locale? locale) {
    final code = locale?.languageCode.toLowerCase() ?? fallback;
    if (catalogs.containsKey(code)) return code;
    return fallback;
  }

  static String text(String code, String key) {
    return catalogs[code]?[key] ?? catalogs[fallback]?[key] ?? key;
  }

  static TextDirection direction(String code) {
    return code == 'ar' ? TextDirection.rtl : TextDirection.ltr;
  }
}

class AppText extends InheritedWidget {
  final String code;

  const AppText({super.key, required this.code, required super.child});

  static AppText of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppText>();
    assert(scope != null, 'AppText introuvable');
    return scope!;
  }

  String t(String key) => AppStrings.text(code, key);

  @override
  bool updateShouldNotify(AppText oldWidget) => oldWidget.code != code;
}
