import 'package:android_dev/screens/home_screen/models/comment_model.dart';
import 'package:android_dev/screens/home_screen/models/post_model.dart';
import 'package:android_dev/screens/home_screen/models/story_model.dart';

class PostServices {
  final List<PostModel> posts = [];
  final List<StoryModel> stories = [];

  PostServices();

  void addPost(PostModel post) => posts.add(post);
  void batchAddPosts(List<PostModel> newPosts) => posts.addAll(newPosts);
  void addStory(StoryModel story) => stories.add(story);
  void batchAddStories(List<StoryModel> newStories) => stories.addAll(newStories);

  PostModel likePost(PostModel post) {
    return post.copyWith(
      isLiked: !post.isLiked,
      likeCount: post.isLiked ? post.likeCount - 1 : post.likeCount + 1,
    );
  }

  PostModel commentOnPost(PostModel post, CommentModel comment) {
    return post.copyWith(comments: [...post.comments, comment]);
  }
}