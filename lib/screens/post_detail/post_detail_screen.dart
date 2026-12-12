import 'package:android_dev/screens/content/comment_composer.dart';
import 'package:android_dev/screens/content/comment_widget.dart';
import 'package:android_dev/screens/content/post_widget.dart';
import 'package:android_dev/screens/home_screen/state/feed_controller.dart';
import 'package:android_dev/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Экран деталей поста: маршрут /post/:id.
/// Пост и комментарии читаются из базы по id, поэтому экран работает и офлайн.
class PostDetailScreen extends ConsumerWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(postProvider(postId));
    final comments = ref.watch(commentsProvider(postId));

    return Scaffold(
      appBar: AppBar(title: const Text('Пост')), // стрелка «назад» добавляется автоматически
      body: post.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: 'Не удалось загрузить пост',
          onRetry: () => ref.invalidate(postProvider(postId)),
        ),
        data: (p) => p == null
            ? const EmptyView(message: 'Пост не найден', icon: Icons.search_off)
            : Column(
                children: [
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(child: PostWidget(post: p, openDetailsOnTap: false)),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          sliver: SliverToBoxAdapter(
                            child: Text(
                              'Комментарии',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ),
                        ...comments.when<List<Widget>>(
                          loading: () => const [
                            SliverToBoxAdapter(
                              child: Padding(padding: EdgeInsets.all(24), child: LoadingView()),
                            ),
                          ],
                          error: (e, _) => [
                            SliverToBoxAdapter(
                              child: ErrorView(
                                message: 'Не удалось загрузить комментарии',
                                onRetry: () => ref.invalidate(commentsProvider(postId)),
                              ),
                            ),
                          ],
                          data: (list) => list.isEmpty
                              ? const [
                                  SliverToBoxAdapter(
                                    child: EmptyView(
                                      message: 'Пока нет комментариев',
                                      icon: Icons.chat_bubble_outline,
                                    ),
                                  ),
                                ]
                              : [
                                  SliverList.builder(
                                    itemCount: list.length,
                                    itemBuilder: (context, i) => CommentWidget(comment: list[i]),
                                  ),
                                ],
                        ),
                      ],
                    ),
                  ),
                  SafeArea(top: false, child: CommentComposer(postId: postId)),
                ],
              ),
      ),
    );
  }
}
