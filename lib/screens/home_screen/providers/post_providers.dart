import "package:android_dev/screens/home_screen/data/posts_data.dart";
import "package:android_dev/screens/home_screen/data/stories_data.dart";
import "package:android_dev/screens/home_screen/models/comment_model.dart";
import "package:android_dev/screens/home_screen/models/post_model.dart";
import "package:android_dev/screens/home_screen/models/story_model.dart";
import "package:android_dev/screens/home_screen/services/post_services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

// 1) DI: сервис создаётся ОДИН раз здесь, остальные получают его через ref
final postServicesProvider = Provider<PostServices>((ref) {
  final service = PostServices();
  service.batchAddPosts(postsData);
  service.batchAddStories(storiesData);
  return service;
});

// 2) Сторисы берутся из сервиса
final storiesProvider = Provider<List<StoryModel>>((ref) {
  return ref.watch(postServicesProvider).stories;
});

// 3) Менеджер постов: хранит состояние и меняет его через сервис
class PostsNotifier extends Notifier<List<PostModel>> {
  @override
  List<PostModel> build() {
    return List.of(ref.read(postServicesProvider).posts);
  }

  void toggleLike(int index) {
    final service = ref.read(postServicesProvider);
    final newState = [...state];
    newState[index] = service.likePost(state[index]);
    state = newState;
  }

  void addComment(int index, CommentModel comment) {
    final service = ref.read(postServicesProvider);
    final newState = [...state];
    newState[index] = service.commentOnPost(state[index], comment);
    state = newState;
  }
}

final postsProvider =
NotifierProvider<PostsNotifier, List<PostModel>>(PostsNotifier.new);