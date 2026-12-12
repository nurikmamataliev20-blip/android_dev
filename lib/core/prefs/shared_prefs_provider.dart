import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences открываем один раз в main() и отдаём через провайдер.
/// Так настройки читаются синхронно, а в тестах провайдер легко подменить.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope (see main.dart)',
  );
});
