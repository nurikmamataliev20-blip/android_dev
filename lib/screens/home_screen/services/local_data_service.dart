import 'package:android_dev/core/db/app_database.dart';
import 'package:android_dev/core/db/database_provider.dart';
import 'package:android_dev/screens/home_screen/models/comment_model.dart';
import 'package:android_dev/screens/home_screen/models/post_model.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _avatar(String? url, String name) => url ?? 'https://i.pravatar.cc/100?u=$name';

/// Все операции с базой для ленты. Виджеты про SQL ничего не знают.
class LocalDataService {
  LocalDataService(this._db);

  final AppDatabase _db;

  /// Лента: лайки и комментарии считаются запросом, isLiked зависит от текущего пользователя.
  /// readsFrom говорит Drift, при изменении каких таблиц надо заново выдать данные в поток.
  Stream<List<PostModel>> watchFeed(String currentUserId) {
    return _db
        .customSelect(
      '''
          SELECT p.id, p.author_id, p.image_url, p.caption,
                 u.nickname AS author_name, u.avatar_url AS author_avatar,
                 (SELECT COUNT(*) FROM likes l WHERE l.post_id = p.id) AS like_count,
                 (SELECT COUNT(*) FROM comments c WHERE c.post_id = p.id) AS comment_count,
                 EXISTS(SELECT 1 FROM likes l WHERE l.post_id = p.id AND l.user_id = ?) AS is_liked
          FROM posts p
          JOIN users u ON u.id = p.author_id
          ORDER BY p.created_at DESC, p.id ASC
          ''',
      variables: [Variable.withString(currentUserId)],
      readsFrom: {_db.posts, _db.users, _db.likes, _db.comments},
    )
        .watch()
        .map(
          (rows) => rows.map((row) {
        final name = row.read<String>('author_name');
        return PostModel(
          id: row.read<String>('id'),
          authorId: row.read<String>('author_id'),
          authorName: name,
          authorAvatarUrl: _avatar(row.readNullable<String>('author_avatar'), name),
          imageUrl: row.read<String>('image_url'),
          description: row.read<String>('caption'),
          likeCount: row.read<int>('like_count'),
          commentCount: row.read<int>('comment_count'),
          isLiked: row.read<int>('is_liked') == 1,
        );
      }).toList(),
    );
  }

  Stream<List<CommentModel>> watchComments(String postId) {
    return _db
        .customSelect(
      '''
          SELECT c.id, c.body, u.nickname AS author_name, u.avatar_url AS author_avatar
          FROM comments c
          JOIN users u ON u.id = c.author_id
          WHERE c.post_id = ?
          ORDER BY c.created_at ASC, c.id ASC
          ''',
      variables: [Variable.withString(postId)],
      readsFrom: {_db.comments, _db.users},
    )
        .watch()
        .map(
          (rows) => rows.map((row) {
        final name = row.read<String>('author_name');
        return CommentModel(
          id: row.read<int>('id'),
          authorName: name,
          authorAvatarUrl: _avatar(row.readNullable<String>('author_avatar'), name),
          body: row.read<String>('body'),
        );
      }).toList(),
    );
  }

  /// Есть лайк этого пользователя: убираем, нет: ставим.
  Future<void> toggleLike({required String postId, required String userId}) async {
    final existing = await (_db.select(_db.likes)
      ..where((l) => l.postId.equals(postId) & l.userId.equals(userId)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.likes).insert(LikesCompanion.insert(postId: postId, userId: userId));
    } else {
      await (_db.delete(_db.likes)
        ..where((l) => l.postId.equals(postId) & l.userId.equals(userId)))
          .go();
    }
  }

  Future<void> addComment({
    required String postId,
    required String authorId,
    required String body,
  }) async {
    final text = body.trim();
    if (text.isEmpty) return;
    await _db
        .into(_db.comments)
        .insert(CommentsCompanion.insert(postId: postId, authorId: authorId, body: text));
  }
}

final localDataServiceProvider = Provider<LocalDataService>(
      (ref) => LocalDataService(ref.watch(databaseProvider)),
);