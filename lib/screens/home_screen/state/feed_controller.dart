import 'dart:async';

import 'package:android_dev/data/repository/posts_repository.dart';
import 'package:android_dev/screens/home_screen/models/comment_model.dart';
import 'package:android_dev/screens/home_screen/models/post_model.dart';
import 'package:android_dev/screens/home_screen/models/story_model.dart';
import 'package:android_dev/screens/home_screen/data/stories_data.dart';
import 'package:android_dev/screens/home_screen/state/auth_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Лента — это поток из базы. Лайк или комментарий пишутся в базу, и лента обновляется сама.
final feedPostsProvider = StreamProvider<List<PostModel>>((ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return Stream.value(const <PostModel>[]);
  return ref.watch(postsRepositoryProvider).watchFeed(user.id);
});

/// Один пост по id для экрана деталей (/post/:id).
final postProvider = StreamProvider.family<PostModel?, String>((ref, postId) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(postsRepositoryProvider).watchPost(postId, user.id);
});

final commentsProvider = StreamProvider.family<List<CommentModel>, String>((ref, postId) {
  return ref.watch(postsRepositoryProvider).watchComments(postId);
});

final storiesProvider = Provider<List<StoryModel>>((ref) => storiesData);

/// Действия с постами (лайк, комментарий). Берёт id текущего пользователя сам,
/// поэтому виджету достаточно передать id поста.
class FeedController {
  FeedController(this._ref);

  final Ref _ref;

  String? get _userId => _ref.read(authControllerProvider).value?.id;

  Future<void> toggleLike(String postId) async {
    final userId = _userId;
    if (userId == null) return;
    await _ref.read(postsRepositoryProvider).toggleLike(postId: postId, userId: userId);
  }

  Future<void> addComment(String postId, String body) async {
    final userId = _userId;
    if (userId == null) return;
    await _ref
        .read(postsRepositoryProvider)
        .addComment(postId: postId, userId: userId, body: body);
  }
}

final feedControllerProvider = Provider<FeedController>((ref) => FeedController(ref));

/// Состояние синхронизации ленты с API.
/// data(null) — ещё не синхронизировали, data(n) — сохранено n постов,
/// loading — идёт запрос, error — нет сети / ошибка сервера (лента при этом работает из базы).
class FeedSyncController extends AsyncNotifier<int?> {
  // Синхронный build: состояние сразу data(null), а не loading,
  // иначе первый refresh() при старте приложения был бы пропущен.
  @override
  FutureOr<int?> build() => null;

  Future<void> refresh() async {
    if (state.isLoading) return;
    state = const AsyncLoading<int?>();
    final result = await AsyncValue.guard<int?>(
      () => ref.read(postsRepositoryProvider).refreshFromApi(),
    );
    if (!ref.mounted) return;
    if (result.hasError) debugPrint('Feed sync failed: ${result.error}');
    state = result;
  }
}

final feedSyncControllerProvider =
    AsyncNotifierProvider<FeedSyncController, int?>(FeedSyncController.new);
