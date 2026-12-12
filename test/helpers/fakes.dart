import 'dart:async';

import 'package:android_dev/data/api/post_dto.dart';
import 'package:android_dev/data/api/posts_api.dart';
import 'package:android_dev/screens/home_screen/models/comment_model.dart';
import 'package:android_dev/screens/home_screen/models/post_model.dart';
import 'package:android_dev/screens/home_screen/services/local_data_service.dart';

/// Фейковый API: возвращает заданные посты или бросает ошибку (как будто нет сети).
class FakePostsApi implements PostsApi {
  FakePostsApi({this.posts = const [], this.error});

  final List<PostDto> posts;
  final Object? error;
  int calls = 0;

  @override
  Future<PostsResponseDto> getPosts({int limit = 30, int skip = 0}) async {
    calls++;
    if (error != null) throw error!;
    return PostsResponseDto(posts: posts, total: posts.length, skip: skip, limit: limit);
  }
}

/// Фейковая локальная база: просто списки в памяти.
class FakeLocalDataService implements LocalDataService {
  final List<PostRecord> saved = [];
  final List<(String postId, String userId)> likes = [];

  @override
  Future<void> upsertPosts(List<PostRecord> records) async => saved.addAll(records);

  @override
  Future<void> insertPost(PostRecord record) async => saved.add(record);

  @override
  Future<void> toggleLike({required String postId, required String userId}) async =>
      likes.add((postId, userId));

  @override
  Future<void> addComment({
    required String postId,
    required String authorId,
    required String body,
  }) async {}

  @override
  Stream<List<PostModel>> watchFeed(String currentUserId) => const Stream.empty();

  @override
  Stream<PostModel?> watchPost(String postId, String currentUserId) => const Stream.empty();

  @override
  Stream<List<CommentModel>> watchComments(String postId) => const Stream.empty();
}

PostDto postDto(int id, {int userId = 1}) =>
    PostDto(id: id, title: 'Title $id', body: 'Body $id', userId: userId);

PostModel postModel(String id, {String caption = 'Caption'}) => PostModel(
      id: id,
      authorId: 'user-anna',
      authorName: 'anna',
      authorAvatarUrl: 'https://example.com/a.png',
      imageUrl: 'https://example.com/p.png',
      description: caption,
    );
