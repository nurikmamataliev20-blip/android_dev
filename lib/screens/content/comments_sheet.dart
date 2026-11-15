import "package:android_dev/screens/content/comment_widget.dart";
import "package:android_dev/screens/home_screen/models/comment_model.dart";
import "package:android_dev/screens/home_screen/providers/post_providers.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

class CommentsSheet extends ConsumerStatefulWidget {
  final int postIndex;
  const CommentsSheet({super.key, required this.postIndex});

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
    ref.read(postsProvider.notifier).addComment(
      widget.postIndex,
      CommentModel(
        author: 'me',
        avatarUrl: 'https://i.pravatar.cc/100?u=me',
        text: text,
      ),
    );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final post =
    ref.watch(postsProvider.select((posts) => posts[widget.postIndex]));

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
              child: post.comments.isEmpty
                  ? const Center(child: Text('Пока нет комментариев'))
                  : ListView.builder(
                itemCount: post.comments.length,
                itemBuilder: (context, i) =>
                    CommentWidget(comment: post.comments[i]),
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
                  IconButton(icon: const Icon(Icons.send), onPressed: _send),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}