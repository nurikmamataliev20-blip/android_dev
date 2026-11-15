import "package:android_dev/screens/home_screen/models/comment_model.dart";

class PostModel {
  final String? imageUrl;
  final int likeCount;
  final String? description;
  final List<CommentModel> comments;
  final bool isLiked;

  const PostModel({
    this.imageUrl,
    this.likeCount = 0,
    this.description,
    this.comments = const [],
    this.isLiked = false,
  });

  int get commentCount => comments.length;

  PostModel copyWith({
    int? likeCount,
    List<CommentModel>? comments,
    bool? isLiked,
  }) {
    return PostModel(
      imageUrl: imageUrl,
      description: description,
      likeCount: likeCount ?? this.likeCount,
      comments: comments ?? this.comments,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}