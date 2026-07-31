import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/app/app.dart';
import '/gen/strings.g.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LocaleSettings.setLocale(AppLocale.es);
  runApp(TranslationProvider(child: const ProviderScope(child: InventoryApp())));
}
