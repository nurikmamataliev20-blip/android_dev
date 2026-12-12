import 'package:android_dev/core/db/seed_data.dart';
import 'package:android_dev/data/api/api_providers.dart';
import 'package:android_dev/data/api/post_dto.dart';
import 'package:android_dev/data/api/posts_api.dart';
import 'package:android_dev/screens/home_screen/models/comment_model.dart';
import 'package:android_dev/screens/home_screen/models/post_model.dart';
import 'package:android_dev/screens/home_screen/services/local_data_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ошибка формы создания поста (показывается пользователю как есть).
class PostValidationException implements Exception {
  PostValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Единая точка доступа к постам для слоя состояния (Notifier'ов).
///
/// Offline-first: UI читает данные ТОЛЬКО из локальной базы (drift).
/// refreshFromApi() скачивает посты из сети и кладёт их в базу,
/// после чего поток из базы сам выдаёт обновлённую ленту.
/// Без сети лента продолжает работать на сохранённых данных.
class PostsRepository {
  PostsRepository({required PostsApi api, required LocalDataService local, DateTime Function()? clock})
      : _api = api,
        _local = local,
        _clock = clock ?? DateTime.now;

  final PostsApi _api;
  final LocalDataService _local;
  final DateTime Function() _clock;

  Stream<List<PostModel>> watchFeed(String userId) => _local.watchFeed(userId);

  Stream<PostModel?> watchPost(String postId, String userId) => _local.watchPost(postId, userId);

  Stream<List<CommentModel>> watchComments(String postId) => _local.watchComments(postId);

  Future<void> toggleLike({required String postId, required String userId}) =>
      _local.toggleLike(postId: postId, userId: userId);

  Future<void> addComment({required String postId, required String userId, required String body}) =>
      _local.addComment(postId: postId, authorId: userId, body: body);

  /// Скачивает посты из API и сохраняет в базу. Возвращает количество сохранённых постов.
  /// Ошибку сети пробрасывает дальше: её покажет UI, а данные в базе останутся.
  Future<int> refreshFromApi({int limit = 30}) async {
    final response = await _api.getPosts(limit: limit);
    final now = _clock();
    final records = response.posts.map((dto) => mapDto(dto, now)).toList();
    await _local.upsertPosts(records);
    return records.length;
  }

  /// Создаёт пост от имени пользователя. Пустая ссылка на картинку: берём случайную с picsum.
  Future<String> createPost({
    required String userId,
    required String caption,
    String? imageUrl,
  }) async {
    final text = caption.trim();
    if (text.isEmpty) throw PostValidationException('Добавьте подпись к посту');

    final url = imageUrl?.trim() ?? '';
    if (url.isNotEmpty && !(Uri.tryParse(url)?.isAbsolute ?? false)) {
      throw PostValidationException('Ссылка на картинку некорректна');
    }

    final now = _clock();
    final id = 'local-${now.microsecondsSinceEpoch}';
    await _local.insertPost(
      PostRecord(
        id: id,
        authorId: userId,
        imageUrl: url.isEmpty ? 'https://picsum.photos/seed/$id/800/600' : url,
        caption: text,
        createdAt: now,
      ),
    );
    return id;
  }

  /// Перевод поста из API в запись базы.
  /// userId из API (1..208) не совпадает с нашими пользователями, поэтому берём
  /// одного из 10 сид-пользователей по остатку от деления: внешние ключи остаются валидными.
  /// createdAt сдвигаем на id секунд, чтобы порядок в ленте совпадал с порядком API.
  static PostRecord mapDto(PostDto dto, DateTime now) {
    final nick = seedNicknames[(dto.userId - 1) % seedNicknames.length];
    return PostRecord(
      id: 'api-${dto.id}',
      authorId: 'user-$nick',
      imageUrl: 'https://picsum.photos/seed/api${dto.id}/800/600',
      caption: '${dto.title}\n${dto.body}',
      createdAt: now.subtract(Duration(seconds: dto.id)),
    );
  }
}

final postsRepositoryProvider = Provider<PostsRepository>(
  (ref) => PostsRepository(
    api: ref.watch(postsApiProvider),
    local: ref.watch(localDataServiceProvider),
  ),
);
