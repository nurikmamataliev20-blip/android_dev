import 'dart:convert';
import 'dart:math';

import 'package:android_dev/core/db/app_database.dart';
import 'package:android_dev/core/db/database_provider.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}

class AuthService {
  AuthService(this._db);

  final AppDatabase _db;

  String _newSalt() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  // Пароль в базе не хранится: только хэш от «соль + пароль»
  String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<User?> getUser(String id) =>
      (_db.select(_db.users)..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<User> register({
    required String email,
    required String nickname,
    required String password,
  }) async {
    final mail = email.trim().toLowerCase();
    final nick = nickname.trim();

    if (nick.length < 3) throw AuthException('Никнейм: минимум 3 символа');
    if (!mail.contains('@')) throw AuthException('Введите корректную почту');
    if (password.length < 6) throw AuthException('Пароль: минимум 6 символов');

    final mailTaken =
    await (_db.select(_db.users)..where((u) => u.email.equals(mail))).getSingleOrNull();
    if (mailTaken != null) throw AuthException('Эта почта уже зарегистрирована');

    final nickTaken =
    await (_db.select(_db.users)..where((u) => u.nickname.equals(nick))).getSingleOrNull();
    if (nickTaken != null) throw AuthException('Этот никнейм занят');

    final salt = _newSalt();
    final id = 'user-${DateTime.now().microsecondsSinceEpoch}';
    await _db.into(_db.users).insert(
      UsersCompanion.insert(
        id: id,
        email: mail,
        nickname: nick,
        passwordHash: _hash(salt, password),
        salt: salt,
        avatarUrl: Value('https://i.pravatar.cc/100?u=$nick'),
      ),
    );
    return (await getUser(id))!;
  }

  Future<User> login(String email, String password) async {
    final mail = email.trim().toLowerCase();
    final user =
    await (_db.select(_db.users)..where((u) => u.email.equals(mail))).getSingleOrNull();

    if (user == null || user.passwordHash != _hash(user.salt, password)) {
      throw AuthException('Неверная почта или пароль');
    }
    return user;
  }
}

final authServiceProvider = Provider<AuthService>(
      (ref) => AuthService(ref.watch(databaseProvider)),
);