import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'posts_api.dart';

/// Один экземпляр Dio на всё приложение: таймауты и логирование настраиваются здесь.
Dio createDio() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(LogInterceptor(
        responseBody: false,
        logPrint: (message) => debugPrint(message.toString()),
      ));
  }
  return dio;
}

final dioProvider = Provider<Dio>((ref) {
  final dio = createDio();
  ref.onDispose(dio.close);
  return dio;
});

final postsApiProvider = Provider<PostsApi>((ref) => PostsApi(ref.watch(dioProvider)));
