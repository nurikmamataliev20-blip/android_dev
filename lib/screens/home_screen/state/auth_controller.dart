import 'package:android_dev/core/db/app_database.dart';
import 'package:android_dev/core/prefs/shared_prefs_provider.dart';
import 'package:android_dev/screens/home_screen/services/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Хранит текущего пользователя. null = никто не вошёл.
class AuthController extends AsyncNotifier<User?> {
  static const _sessionKey = 'current_user_id';

  @override
  Future<User?> build() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final id = prefs.getString(_sessionKey);
    if (id == null) return null;
    return ref.read(authServiceProvider).getUser(id);
  }

  Future<void> register({
    required String email,
    required String nickname,
    required String password,
  }) async {
    final user = await ref
        .read(authServiceProvider)
        .register(email: email, nickname: nickname, password: password);
    await _saveSession(user);
  }

  Future<void> login(String email, String password) async {
    final user = await ref.read(authServiceProvider).login(email, password);
    await _saveSession(user);
  }

  Future<void> logout() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_sessionKey);
    state = const AsyncData(null);
  }

  Future<void> _saveSession(User user) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_sessionKey, user.id);
    state = AsyncData(user);
  }
}

final authControllerProvider =
AsyncNotifierProvider<AuthController, User?>(AuthController.new);