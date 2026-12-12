import 'package:json_annotation/json_annotation.dart';

part 'post_dto.g.dart';

/// Ответ https://dummyjson.com/posts: { posts: [...], total, skip, limit }
@JsonSerializable(createToJson: false)
class PostsResponseDto {
  const PostsResponseDto({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<PostDto> posts;
  final int total;
  final int skip;
  final int limit;

  factory PostsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PostsResponseDtoFromJson(json);
}

/// Один пост из API. Нас интересуют только нужные поля, остальные json_serializable игнорирует.
@JsonSerializable(createToJson: false)
class PostDto {
  const PostDto({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    this.tags = const [],
    this.reactions,
  });

  final int id;
  final String title;
  final String body;
  final int userId;
  final List<String> tags;
  final ReactionsDto? reactions;

  factory PostDto.fromJson(Map<String, dynamic> json) => _$PostDtoFromJson(json);
}

@JsonSerializable(createToJson: false)
class ReactionsDto {
  const ReactionsDto({this.likes = 0, this.dislikes = 0});

  final int likes;
  final int dislikes;

  factory ReactionsDto.fromJson(Map<String, dynamic> json) => _$ReactionsDtoFromJson(json);
}
