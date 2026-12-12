import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'post_dto.dart';

part 'posts_api.g.dart';

/// Описание REST API. Реализацию (_PostsApi) генерирует retrofit_generator
/// командой `dart run build_runner build`.
@RestApi(baseUrl: 'https://dummyjson.com')
abstract class PostsApi {
  factory PostsApi(Dio dio, {String? baseUrl}) = _PostsApi;

  @GET('/posts')
  Future<PostsResponseDto> getPosts({
    @Query('limit') int limit = 30,
    @Query('skip') int skip = 0,
  });
}
