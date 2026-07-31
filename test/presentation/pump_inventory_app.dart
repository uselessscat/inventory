import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:inventory/gen/strings.g.dart';

Widget pumpInventoryApp({required Widget child, List<Override> overrides = const []}) {
  LocaleSettings.setLocale(AppLocale.es);

  return TranslationProvider(
    child: ProviderScope(overrides: overrides, child: child),
  );
}
