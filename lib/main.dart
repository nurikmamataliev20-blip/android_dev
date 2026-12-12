import 'package:android_dev/core/background/background_sync.dart';
import 'package:android_dev/core/lifecycle/app_lifecycle_observer.dart';
import 'package:android_dev/core/prefs/shared_prefs_provider.dart';
import 'package:android_dev/core/router/app_router.dart';
import 'package:android_dev/core/theme/app_theme.dart';
import 'package:android_dev/core/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  try {
    await const BackgroundSyncScheduler().init();
  } catch (e) {
    // фоновая синхронизация не должна мешать запуску приложения
    debugPrint('WorkManager init failed: $e');
  }
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MainApp(),
    ),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppLifecycleObserver(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Instaclone',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ref.watch(themeControllerProvider),
        routerConfig: ref.watch(routerProvider),
      ),
    );
  }
}
