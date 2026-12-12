import 'dart:ui';

import 'package:android_dev/core/background/notification_service.dart';
import 'package:android_dev/core/db/app_database.dart';
import 'package:android_dev/data/api/api_providers.dart';
import 'package:android_dev/data/api/posts_api.dart';
import 'package:android_dev/data/repository/posts_repository.dart';
import 'package:android_dev/screens/home_screen/services/local_data_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

/// Имена задач WorkManager.
const feedSyncTask = 'feedSync';
const periodicFeedSyncName = 'periodic-feed-sync';
const oneOffFeedSyncName = 'one-off-feed-sync';

/// Точка входа фонового изолята. Должна быть top-level функцией с vm:entry-point,
/// иначе в release-сборке компилятор её выкинет.
///
/// В фоне Riverpod-дерева нет, поэтому зависимости собираем вручную теми же
/// классами, что и в приложении (Dio -> PostsApi -> PostsRepository + база).
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    DartPluginRegistrant.ensureInitialized();
    debugPrint('[workmanager] start $task');

    final db = AppDatabase();
    final dio = createDio();
    try {
      final repository = PostsRepository(api: PostsApi(dio), local: LocalDataService(db));
      final count = await repository.refreshFromApi();
      await NotificationService().showFeedSynced(count);
      debugPrint('[workmanager] synced $count posts');
      return true;
    } catch (e) {
      debugPrint('[workmanager] failed: $e');
      return false; // WorkManager повторит задачу позже
    } finally {
      dio.close();
      await db.close();
    }
  });
}

/// Регистрация фоновых задач. Вызывается из main() и из профиля (кнопка для демо).
class BackgroundSyncScheduler {
  const BackgroundSyncScheduler();

  static final _constraints = Constraints(networkType: NetworkType.connected);

  Future<void> init() async {
    await Workmanager().initialize(callbackDispatcher);
    // Периодическая задача: минимум раз в 15 минут (ограничение Android).
    await Workmanager().registerPeriodicTask(
      periodicFeedSyncName,
      feedSyncTask,
      frequency: const Duration(minutes: 15),
      constraints: _constraints,
    );
  }

  /// Разовая задача: запускается почти сразу, удобно показать на защите.
  Future<void> runOnceNow() => Workmanager().registerOneOffTask(
        oneOffFeedSyncName,
        feedSyncTask,
        constraints: _constraints,
      );
}

final backgroundSyncSchedulerProvider =
    Provider<BackgroundSyncScheduler>((ref) => const BackgroundSyncScheduler());

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());
