# Instaclone

An Instagram-like Android app built with Flutter for the mobile development final project.
You can sign up, scroll a feed of posts with stories, like posts, comment, open a post on its own
screen, publish your own post, and switch between light and dark themes. The feed works offline:
posts are cached in a local SQLite database and synced from a REST API, both in the app and
in the background with WorkManager.

## Track: Flutter

I chose the Flutter track because one Dart codebase gives a fast UI iteration loop (hot reload),
Riverpod makes state and dependency injection explicit and testable, and the course
material maps each Android concept (ViewModel, Retrofit, Room, WorkManager) to a Flutter package.

## Screenshots

| Light | Dark |
|---|---|
| ![Light theme](docs/screenshots/light.png) | ![Dark theme](docs/screenshots/dark.png) |

_(Placeholders: add real screenshots to `docs/screenshots/`.)_

## Setup

Requirements: Flutter 3.47+, Dart 3.13+, an Android device or emulator.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generates *.g.dart (drift, retrofit, json_serializable)
flutter analyze
flutter test
flutter run
```

On Windows PowerShell:

```powershell
cmd /c "C:\flutter\bin\flutter.bat pub get"
cmd /c "C:\flutter\bin\dart.bat run build_runner build --delete-conflicting-outputs"
cmd /c "C:\flutter\bin\flutter.bat analyze"
cmd /c "C:\flutter\bin\flutter.bat test"
```

To demo offline mode: open the app once with internet (posts and images get cached), then turn on
airplane mode and restart the app. The feed, likes, comments and new posts still work.

## API

- Posts: [`https://dummyjson.com/posts`](https://dummyjson.com/posts) (public, no key), via `dio` + `retrofit` + `json_serializable`.
- Images: `https://picsum.photos/seed/<id>/800/600`, avatars: `https://i.pravatar.cc`.

API posts are mapped to local users (`userId` modulo 10 seed users), so foreign keys stay valid,
and upserted into drift. The UI reads only from the database.

## Architecture

```
UI (screens/, widgets/)          ConsumerWidgets, no HTTP/SQL
   │ ref.watch / ref.read
State (screens/home_screen/state) Notifier / AsyncNotifier / StreamProvider
   │
Repository (data/repository)      PostsRepository: offline-first, single entry point
   ├── PostsApi (data/api)        dio + retrofit, typed DTOs
   └── LocalDataService           drift queries (core/db)
```

Dependencies are supplied through Riverpod providers:
`dioProvider → postsApiProvider → postsRepositoryProvider ← localDataServiceProvider ← databaseProvider`.
Tests replace them with fakes through `ProviderScope`/`ProviderContainer` overrides.

## Requirements → files

| Requirement | Where |
|---|---|
| 4+ screens | `screens/tabs/home_tab.dart` (feed), `screens/post_detail/post_detail_screen.dart`, `screens/create_post/create_post_screen.dart`, `screens/tabs/profile_tab.dart`, `screens/auth/auth_screen.dart` |
| Lazy list with real data | `screens/tabs/home_tab.dart` (`ListView.builder` over the drift stream), `screens/content/stories_list.dart` |
| Material 3, light + dark, `ColorScheme.fromSeed` | `core/theme/app_theme.dart`, `main.dart` |
| Theme saved in shared_preferences | `core/theme/theme_controller.dart`, `core/prefs/shared_prefs_provider.dart`, switch in `screens/tabs/profile_tab.dart` |
| Animation | `widgets/animated_indexed_stack.dart` (tab transitions), `Hero` in `screens/content/post_widget.dart` |
| Accessibility | semantic labels on bottom bar tabs (`screens/main_screen.dart`), tooltips on icon buttons, labels on images in `widgets/app_network_image.dart`, `widgets/avatar.dart` |
| Riverpod state, no logic in widgets | `screens/home_screen/state/*.dart` |
| go_router: shell (tabs) + parameterised route | `core/router/app_router.dart` (`StatefulShellRoute`, `/post/:id`), `screens/main_screen.dart` |
| Auth redirect | `screens/auth/auth_gate.dart` (`authRedirect`), `core/router/app_router.dart` |
| Loading / error with retry / empty (`AsyncValue`) | `widgets/state_views.dart`, used in `home_tab.dart`, `post_detail_screen.dart`, `comments_sheet.dart` |
| REST API with dio/retrofit + JSON models | `data/api/posts_api.dart`, `data/api/post_dto.dart`, `data/api/api_providers.dart` |
| Repository layer + DI through providers | `data/repository/posts_repository.dart` |
| drift DB (offline cache + user data) | `core/db/app_database.dart`, `screens/home_screen/services/local_data_service.dart` |
| shared_preferences | session in `screens/home_screen/state/auth_controller.dart`, theme in `theme_controller.dart` |
| Cached network images with placeholders | `widgets/app_network_image.dart` (`cached_network_image`) |
| Lifecycle (resume refresh, rotation) | `core/lifecycle/app_lifecycle_observer.dart`; state lives in Riverpod so it survives rotation |
| WorkManager task + notification + Android 13 permission | `core/background/background_sync.dart`, `core/background/notification_service.dart`, `android/app/src/main/AndroidManifest.xml` |
| Create post form | `screens/create_post/create_post_screen.dart`, `screens/home_screen/state/create_post_controller.dart` |
| 5+ unit tests | `test/unit/posts_repository_test.dart`, `test/unit/notifiers_test.dart`, `test/unit/auth_redirect_test.dart` |
| 3+ widget tests | `test/widget/screens_test.dart`, `test/tab_switch_test.dart` |
| Auth with hashed passwords | `screens/home_screen/services/auth_service.dart` (SHA-256 + salt) |

Code explanations for every file: [`docs/EXPLAIN.md`](docs/EXPLAIN.md).
