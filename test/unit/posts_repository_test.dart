import 'package:android_dev/data/repository/posts_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  final now = DateTime(2026, 12, 12, 12);

  group('PostsRepository', () {
    test('mapDto maps API user to a seed user by modulo and builds picsum url', () {
      final record = PostsRepository.mapDto(postDto(7, userId: 11), now);

      expect(record.id, 'api-7');
      expect(record.authorId, 'user-anna'); // (11 - 1) % 10 == 0 -> первый сид-пользователь
      expect(record.imageUrl, 'https://picsum.photos/seed/api7/800/600');
      expect(record.caption, 'Title 7\nBody 7');
      expect(record.createdAt, now.subtract(const Duration(seconds: 7)));
    });

    test('refreshFromApi saves every API post into the local DB', () async {
      final api = FakePostsApi(posts: [postDto(1), postDto(2), postDto(3)]);
      final local = FakeLocalDataService();
      final repo = PostsRepository(api: api, local: local, clock: () => now);

      final count = await repo.refreshFromApi();

      expect(count, 3);
      expect(api.calls, 1);
      expect(local.saved.map((r) => r.id), ['api-1', 'api-2', 'api-3']);
    });

    test('refreshFromApi rethrows network errors and keeps local data untouched', () async {
      final local = FakeLocalDataService();
      final repo = PostsRepository(
        api: FakePostsApi(error: Exception('offline')),
        local: local,
      );

      await expectLater(repo.refreshFromApi(), throwsException);
      expect(local.saved, isEmpty);
    });

    test('createPost rejects an empty caption', () async {
      final local = FakeLocalDataService();
      final repo = PostsRepository(api: FakePostsApi(), local: local);

      await expectLater(
        repo.createPost(userId: 'user-anna', caption: '   '),
        throwsA(isA<PostValidationException>()),
      );
      expect(local.saved, isEmpty);
    });

    test('createPost uses a random picsum image when url is empty', () async {
      final local = FakeLocalDataService();
      final repo = PostsRepository(api: FakePostsApi(), local: local, clock: () => now);

      final id = await repo.createPost(userId: 'user-anna', caption: ' Hello ', imageUrl: '');

      final saved = local.saved.single;
      expect(saved.id, id);
      expect(saved.authorId, 'user-anna');
      expect(saved.caption, 'Hello');
      expect(saved.imageUrl, startsWith('https://picsum.photos/seed/local-'));
      expect(saved.createdAt, now);
    });
  });
}
