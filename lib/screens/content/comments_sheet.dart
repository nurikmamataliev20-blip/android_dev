import "package:android_dev/screens/content/comment_composer.dart";
import "package:android_dev/screens/content/comment_widget.dart";
import "package:android_dev/screens/home_screen/state/feed_controller.dart";
import "package:android_dev/widgets/state_views.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

class CommentsSheet extends ConsumerWidget {
  final String postId;
  const CommentsSheet({super.key, required this.postId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comments = ref.watch(commentsProvider(postId));

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: 420,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Комментарии', style: Theme.of(context).textTheme.titleMedium),
            ),
            const Divider(height: 1),
            Expanded(
              child: comments.when(
                loading: () => const LoadingView(),
                error: (e, _) => ErrorView(
                  message: 'Не удалось загрузить комментарии',
                  onRetry: () => ref.invalidate(commentsProvider(postId)),
                ),
                data: (list) => list.isEmpty
                    ? const EmptyView(
                        message: 'Пока нет комментариев',
                        icon: Icons.chat_bubble_outline,
                      )
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) => CommentWidget(comment: list[i]),
                      ),
              ),
            ),
            CommentComposer(postId: postId),
          ],
        ),
      ),
    );
  }
}
