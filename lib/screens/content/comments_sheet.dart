import "package:android_dev/screens/content/comment_widget.dart";
import "package:android_dev/screens/home_screen/state/feed_controller.dart";
import "package:android_dev/widgets/state_views.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

class CommentsSheet extends ConsumerStatefulWidget {
  final String postId;
  const CommentsSheet({super.key, required this.postId});

  @override
  ConsumerState<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<CommentsSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ref.read(feedControllerProvider).addComment(widget.postId, text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final comments = ref.watch(commentsProvider(widget.postId));

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: 420,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Комментарии',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: comments.when(
                loading: () => const LoadingView(),
                error: (e, _) => ErrorView(
                  message: 'Не удалось загрузить комментарии',
                  onRetry: () => ref.invalidate(commentsProvider(widget.postId)),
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
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Добавить комментарий...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Отправить',
                    icon: const Icon(Icons.send),
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}