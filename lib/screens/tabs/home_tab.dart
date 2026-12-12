import "package:android_dev/screens/content/post_widget.dart";
import "package:android_dev/screens/content/stories_list.dart";
import "package:android_dev/screens/home_screen/state/feed_controller.dart";
import "package:android_dev/widgets/state_views.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  Future<void> _sync(WidgetRef ref) => ref.read(feedSyncControllerProvider.notifier).refresh();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider);
    final posts = ref.watch(feedPostsProvider);
    final isSyncing = ref.watch(feedSyncControllerProvider).isLoading;

    // Ошибка синхронизации не ломает ленту: она работает из базы, просто сообщаем.
    ref.listen(feedSyncControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: const Text('Нет сети. Показаны сохранённые посты'),
              action: SnackBarAction(label: 'Повторить', onPressed: () => _sync(ref)),
            ),
          );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Instaclone'),
        actions: [
          IconButton(
            tooltip: 'Обновить ленту',
            icon: const Icon(Icons.refresh),
            onPressed: isSyncing ? null : () => _sync(ref),
          ),
        ],
        bottom: isSyncing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: posts.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: 'Не удалось загрузить ленту',
          onRetry: () => ref.invalidate(feedPostsProvider),
        ),
        data: (list) => list.isEmpty
            ? EmptyView(
                message: 'Постов пока нет',
                icon: Icons.photo_library_outlined,
                actionLabel: 'Загрузить из сети',
                onAction: () => _sync(ref),
              )
            : RefreshIndicator(
                onRefresh: () => _sync(ref),
                // Ленивый список: строятся только видимые элементы. Нулевой элемент — истории.
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: list.length + 1,
                  itemBuilder: (context, index) => index == 0
                      ? StoriesList(stories: stories)
                      : PostWidget(key: ValueKey(list[index - 1].id), post: list[index - 1]),
                ),
              ),
      ),
    );
  }
}
