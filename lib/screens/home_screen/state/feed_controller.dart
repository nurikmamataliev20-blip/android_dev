import 'package:android_dev/screens/home_screen/models/comment_model.dart';
import 'package:android_dev/screens/home_screen/models/post_model.dart';
import 'package:android_dev/screens/home_screen/models/story_model.dart';
import 'package:android_dev/screens/home_screen/data/stories_data.dart';
import 'package:android_dev/screens/home_screen/services/local_data_service.dart';
import 'package:android_dev/screens/home_screen/state/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Лента — это поток из базы. Лайк или комментарий пишутся в базу, и лента обновляется сама.
final feedPostsProvider = StreamProvider<List<PostModel>>((ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return Stream.value(const <PostModel>[]);
  return ref.watch(localDataServiceProvider).watchFeed(user.id);
});

final commentsProvider = StreamProvider.family<List<CommentModel>, String>((ref, postId) {
  return ref.watch(localDataServiceProvider).watchComments(postId);
});

final storiesProvider = Provider<List<StoryModel>>((ref) => storiesData);

class FeedController {
  FeedController(this._ref);

  final Ref _ref;

  String? get _userId => _ref.read(authControllerProvider).value?.id;

  Future<void> toggleLike(String postId) async {
    final userId = _userId;
    if (userId == null) return;
    await _ref.read(localDataServiceProvider).toggleLike(postId: postId, userId: userId);
  }

  Future<void> addComment(String postId, String body) async {
    final userId = _userId;
    if (userId == null) return;
    await _ref
        .read(localDataServiceProvider)
        .addComment(postId: postId, authorId: userId, body: body);
  }
}

final feedControllerProvider = Provider<FeedController>((ref) => FeedController(ref));