import "package:android_dev/screens/content/comments_sheet.dart";
import "package:android_dev/screens/home_screen/models/post_model.dart";
import "package:android_dev/screens/home_screen/state/feed_controller.dart";
import "package:android_dev/widgets/app_network_image.dart";
import "package:android_dev/widgets/avatar.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";

class PostWidget extends ConsumerWidget {
  final PostModel post;

  /// В ленте тап по фото открывает /post/:id, на самом экране деталей — нет.
  final bool openDetailsOnTap;

  const PostWidget({super.key, required this.post, this.openDetailsOnTap = true});

  void _openDetails(BuildContext context) => context.push('/post/${post.id}');

  void _openComments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CommentsSheet(postId: post.id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Row(
                children: [
                  Avatar(imageUrl: post.authorAvatarUrl, radius: 16, label: post.authorName),
                  const SizedBox(width: 8),
                  Text(post.authorName, style: text.titleSmall),
                  const Spacer(),
                  if (openDetailsOnTap)
                    IconButton(
                      tooltip: 'Открыть пост',
                      icon: const Icon(Icons.open_in_full, size: 20),
                      onPressed: () => _openDetails(context),
                    ),
                ],
              ),
            ),
            GestureDetector(
              onTap: openDetailsOnTap ? () => _openDetails(context) : null,
              onDoubleTap: () => ref.read(feedControllerProvider).toggleLike(post.id),
              // Hero: фото «перелетает» из ленты на экран деталей
              child: Hero(
                tag: 'post-image-${post.id}',
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: AppNetworkImage(
                    url: post.imageUrl,
                    width: double.infinity,
                    semanticLabel: 'Фото поста ${post.authorName}',
                  ),
                ),
              ),
            ),
            Row(
              children: [
                IconButton(
                  tooltip: post.isLiked ? 'Убрать лайк' : 'Поставить лайк',
                  icon: Icon(
                    post.isLiked ? Icons.favorite : Icons.favorite_border,
                    color: post.isLiked ? scheme.primary : null,
                  ),
                  onPressed: () => ref.read(feedControllerProvider).toggleLike(post.id),
                ),
                IconButton(
                  tooltip: 'Комментарии',
                  icon: const Icon(Icons.mode_comment_outlined),
                  onPressed: () => _openComments(context),
                ),
                IconButton(
                  tooltip: 'Поделиться',
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () {},
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Сохранить',
                  icon: const Icon(Icons.bookmark_border),
                  onPressed: () {},
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Лайков: ${post.likeCount}', style: text.titleSmall),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: Text(
                post.description,
                style: text.bodyLarge,
                maxLines: openDetailsOnTap ? 3 : null,
                overflow: openDetailsOnTap ? TextOverflow.ellipsis : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GestureDetector(
                onTap: () => _openComments(context),
                child: Text(
                  'Все комментарии (${post.commentCount})',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
