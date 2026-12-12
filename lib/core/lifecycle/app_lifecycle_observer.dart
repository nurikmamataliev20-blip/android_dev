import 'package:android_dev/core/background/background_sync.dart';
import 'package:android_dev/screens/home_screen/state/feed_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Следит за жизненным циклом приложения (аналог onResume/onPause у Activity).
/// При старте и при возврате в приложение обновляет ленту из API,
/// паузу и возврат пишет в лог (видно в консоли `flutter run`).
class AppLifecycleObserver extends ConsumerStatefulWidget {
  const AppLifecycleObserver({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLifecycleObserver> createState() => _AppLifecycleObserverState();
}

class _AppLifecycleObserverState extends ConsumerState<AppLifecycleObserver> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onResume: () {
        debugPrint('[lifecycle] resume -> refreshing feed');
        _syncFeed();
      },
      onPause: () => debugPrint('[lifecycle] pause'),
      onDetach: () => debugPrint('[lifecycle] detach'),
    );
    // первая синхронизация после того, как построился первый кадр
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncFeed();
      // Android 13+: спрашиваем разрешение на уведомления для фоновой синхронизации
      ref.read(notificationServiceProvider).requestPermission().catchError((Object e) {
        debugPrint('[notifications] permission request failed: $e');
        return false;
      });
    });
  }

  void _syncFeed() {
    if (!mounted) return;
    ref.read(feedSyncControllerProvider.notifier).refresh();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
