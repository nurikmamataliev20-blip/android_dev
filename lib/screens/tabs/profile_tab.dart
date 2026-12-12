import 'package:android_dev/core/background/background_sync.dart';
import 'package:android_dev/core/theme/theme_controller.dart';
import 'package:android_dev/screens/home_screen/state/auth_controller.dart';
import 'package:android_dev/widgets/avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  Future<void> _runBackgroundSync(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(notificationServiceProvider).requestPermission();
    await ref.read(backgroundSyncSchedulerProvider).runOnceNow();
    messenger.showSnackBar(
      const SnackBar(content: Text('Фоновая задача запущена, ждите уведомление')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    final themeMode = ref.watch(themeControllerProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: user == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Avatar(
                    imageUrl: user.avatarUrl ?? 'https://i.pravatar.cc/100?u=${user.nickname}',
                    radius: 48,
                    label: user.nickname,
                  ),
                ),
                const SizedBox(height: 16),
                Text(user.nickname, textAlign: TextAlign.center, style: text.headlineSmall),
                Text(
                  user.email,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 32),
                Text('Тема', style: text.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode),
                      label: Text('Светлая'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto),
                      label: Text('Система'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode),
                      label: Text('Тёмная'),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) =>
                      ref.read(themeControllerProvider.notifier).setMode(selection.first),
                ),
                const SizedBox(height: 32),
                Text('Фоновая синхронизация', style: text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'WorkManager обновляет ленту каждые 15 минут и присылает уведомление.',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () => _runBackgroundSync(context, ref),
                  icon: const Icon(Icons.sync),
                  label: const Text('Запустить сейчас'),
                ),
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Выйти'),
                ),
              ],
            ),
    );
  }
}
