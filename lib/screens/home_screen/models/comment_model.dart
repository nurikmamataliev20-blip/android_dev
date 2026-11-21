class CommentModel {
  final int id;
  final String authorName;
  final String authorAvatarUrl;
  final String body;

  const CommentModel({
    required this.id,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.body,
  });
}