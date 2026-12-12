import 'dart:async';

import 'package:android_dev/data/repository/posts_repository.dart';
import 'package:android_dev/screens/home_screen/state/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Состояние формы создания поста.
/// data(null) — форма ждёт ввода, loading — сохраняем, data(id) — пост создан,
/// error — ошибка валидации или базы (текст показывается под формой).
class CreatePostController extends AsyncNotifier<String?> {
  @override
  FutureOr<String?> build() => null;

  /// Возвращает true, если пост сохранён.
  Future<bool> submit({required String caption, String? imageUrl}) async {
    final user = ref.read(authControllerProvider).value;
    if (user == null) {
      state = AsyncError(PostValidationException('Сначала войдите в аккаунт'), StackTrace.current);
      return false;
    }

    state = const AsyncLoading<String?>();
    final result = await AsyncValue.guard<String?>(
      () => ref
          .read(postsRepositoryProvider)
          .createPost(userId: user.id, caption: caption, imageUrl: imageUrl),
    );
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }

  void reset() => state = const AsyncData<String?>(null);
}

final createPostControllerProvider =
    AsyncNotifierProvider<CreatePostController, String?>(CreatePostController.new);
