class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorAvatarUrl;
  final String imageUrl;
  final String description;
  final int likeCount;
  final int commentCount;
  final bool isLiked;

  const PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.imageUrl,
    required this.description,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
  });
}