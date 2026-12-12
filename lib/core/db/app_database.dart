import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'seed_data.dart';

part 'app_database.g.dart';

class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text().unique()();
  TextColumn get nickname => text().unique()();
  TextColumn get passwordHash => text()();
  TextColumn get salt => text()();
  TextColumn get avatarUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Posts extends Table {
  TextColumn get id => text()();
  TextColumn get authorId => text().references(Users, #id)();
  TextColumn get imageUrl => text()();
  TextColumn get caption => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Comments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get postId => text().references(Posts, #id)();
  TextColumn get authorId => text().references(Users, #id)();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Likes extends Table {
  TextColumn get postId => text().references(Posts, #id)();
  TextColumn get userId => text().references(Users, #id)();

  @override
  Set<Column<Object>> get primaryKey => {postId, userId};
}

@DriftDatabase(tables: [Users, Posts, Comments, Likes])
class AppDatabase extends _$AppDatabase {
  AppDatabase()
      : super(
          driftDatabase(
            name: 'social_app',
            // база открывается и из приложения, и из фоновой задачи WorkManager
            native: const DriftNativeOptions(shareAcrossIsolates: true),
          ),
        );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seed(); // при первом создании базы кладём 10 юзеров и 20 постов
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON'); // включаем проверку связей
    },
  );

  Future<void> _seed() async {
    await batch((b) {
      b.insertAll(users, [
        for (final nick in seedNicknames)
          UsersCompanion.insert(
            id: 'user-$nick',
            email: '$nick@seed.local',
            nickname: nick,
            passwordHash: '!', // такой хэш никогда не совпадёт: войти под сид-юзером нельзя
            salt: '',
            avatarUrl: Value('https://i.pravatar.cc/100?u=$nick'),
          ),
      ]);

      for (var i = 0; i < seedPosts.length; i++) {
        final postId = 'post-${(i + 1).toString().padLeft(2, '0')}';
        final author = seedNicknames[i % seedNicknames.length];

        b.insert(
          posts,
          PostsCompanion.insert(
            id: postId,
            authorId: 'user-$author',
            imageUrl: 'https://picsum.photos/seed/post${i + 1}/800/600',
            caption: seedPosts[i].caption,
          ),
        );
        for (final (nick, body) in seedPosts[i].comments) {
          b.insert(
            comments,
            CommentsCompanion.insert(postId: postId, authorId: 'user-$nick', body: body),
          );
        }
        // у каждого поста несколько стартовых лайков от сид-пользователей
        for (var k = 0; k < (i % 9) + 1; k++) {
          b.insert(
            likes,
            LikesCompanion.insert(postId: postId, userId: 'user-${seedNicknames[k]}'),
          );
        }
      }
    });
  }
}