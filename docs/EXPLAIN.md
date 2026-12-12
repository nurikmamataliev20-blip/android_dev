# Объяснение кода (для защиты)

Для каждого нового или изменённого файла: что он делает и почему так.
Пути указаны от папки `lib/`, если не сказано иначе.

## Как всё связано (одной картинкой)

```
Виджет  --ref.watch-->  Provider/Notifier  -->  PostsRepository  -->  PostsApi (dio + retrofit, сеть)
                                                     \-->  LocalDataService (drift, SQLite)
```

UI читает ленту **только из базы**. Сеть нужна лишь чтобы положить в базу новые посты.
Поэтому в режиме полёта лента продолжает работать: это и есть offline-first.

---

## Этап 1. Тема Material 3 и тёмный режим

**core/theme/app_theme.dart** — две темы, светлая и тёмная, из одного seed-цвета через
`ColorScheme.fromSeed`. Flutter сам генерирует всю палитру (primary, surface, error...)
по правилам Material 3. Виджеты больше не используют `Colors.white`/`Colors.grey`, а берут цвета из
`Theme.of(context).colorScheme`, поэтому тёмная тема работает везде автоматически.

**core/theme/theme_controller.dart** — `Notifier<ThemeMode>`: хранит выбор
«светлая / тёмная / система». При изменении сохраняет его в shared_preferences, а при запуске
читает обратно. Notifier, а не setState, потому что тема нужна всему приложению (MaterialApp),
а переключатель находится в профиле.

**core/prefs/shared_prefs_provider.dart** — провайдер SharedPreferences. Экземпляр создаётся
один раз в `main()` и подставляется через `overrideWithValue`. Благодаря этому настройки читаются
синхронно (тема известна до первого кадра, без мигания), а в тестах провайдер легко подменить.

**main.dart** — перед `runApp` открываем SharedPreferences и инициализируем WorkManager
(в try/catch: если фон не запустится, приложение всё равно откроется). `MaterialApp.router`
получает светлую и тёмную темы, `themeMode` из ThemeController и роутер из `routerProvider`.
Всё обёрнуто в `AppLifecycleObserver`.

**screens/tabs/profile_tab.dart** — профиль: аватар, ник, почта, переключатель темы
(`SegmentedButton`), кнопка запуска фоновой синхронизации и выход. Логики здесь нет: виджет
вызывает методы `themeControllerProvider`, `backgroundSyncSchedulerProvider`, `authControllerProvider`.

Остальные виджеты (auth_screen, post_widget, story_widget, stories_list, placeholder_tab,
main_screen) переведены с хардкод-цветов на `colorScheme` и `textTheme`.

## Этап 2. Сеть, репозиторий, offline-first, кэш картинок

**data/api/post_dto.dart** — модели ответа API (`PostsResponseDto`, `PostDto`, `ReactionsDto`)
с аннотацией `@JsonSerializable`. Код `fromJson` генерирует json_serializable в файл `post_dto.g.dart`
(команда `dart run build_runner build`). Типизированные модели вместо `Map` дают проверку
типов при компиляции и автодополнение.

**data/api/posts_api.dart** — интерфейс REST API в стиле Retrofit: `@GET('/posts')` и параметры
`@Query`. Реализацию `_PostsApi` генерирует retrofit_generator. Это прямой аналог Retrofit в Android.

**data/api/api_providers.dart** — `createDio()` настраивает Dio (таймауты, лог запросов только в debug).
`dioProvider -> postsApiProvider` — цепочка зависимостей через Riverpod (аналог Hilt-модуля).
`createDio()` вынесен в функцию, потому что его же использует фоновая задача, где Riverpod нет.

**data/repository/posts_repository.dart** — главный класс слоя данных. Notifier'ы работают только
с ним и не знают, откуда данные. `refreshFromApi()` скачивает посты, переводит их в записи базы
(`mapDto`) и делает upsert. `createPost()` проверяет ввод и сохраняет пост пользователя.
У API свои userId (1..208), а у нас 10 сид-пользователей, поэтому автор = `seedNicknames[(userId - 1) % 10]`:
внешние ключи в базе остаются валидными. `clock` передаётся в конструктор, чтобы в тестах время было фиксированным.

**screens/home_screen/services/local_data_service.dart** — все SQL-запросы. Добавлены
`watchPost` (один пост для экрана деталей), `upsertPosts` и `insertPost`. Upsert сделан через
`onConflict: DoUpdate`: при повторной синхронизации обновляются только подпись, картинка и автор,
а дата, лайки и комментарии сохраняются. `INSERT OR REPLACE` здесь нельзя: он удаляет строку,
и внешние ключи у лайков и комментариев ломаются. `PostRecord` — простой класс без типов drift,
чтобы репозиторий тестировался без базы.

**core/db/app_database.dart** — добавлен `shareAcrossIsolates: true`: базу одновременно открывают
приложение и фоновая задача WorkManager (это другой изолят). Схема **не менялась**, поэтому
миграция не нужна и `schemaVersion` остался 1.

**screens/home_screen/state/feed_controller.dart** — провайдеры ленты (`feedPostsProvider`),
одного поста (`postProvider.family`), комментариев и `FeedController` для лайков и комментариев
теперь работают через репозиторий. Новый `FeedSyncController` (AsyncNotifier) хранит состояние
синхронизации: идёт / успешно (сколько постов) / ошибка. У него синхронный `build()`, иначе в момент
старта состояние было бы loading и первый `refresh()` пропустился бы.

**widgets/app_network_image.dart** — обёртка над `CachedNetworkImage`: плейсхолдер со спиннером,
при ошибке иконка «битой» картинки. Картинки сохраняются на диск, поэтому после первого просмотра
они видны и в режиме полёта. Флаг `loadImages` выключается только в widget-тестах (там нет сети и плагинов).

**widgets/avatar.dart** — круглая аватарка теперь тоже через кэш (`ClipOval` + `AppNetworkImage`)
и с подписью для screen reader.

## Этап 3. Состояния экранов, форма поста, жизненный цикл

**widgets/state_views.dart** — `LoadingView`, `ErrorView` (с кнопкой «Повторить»), `EmptyView`.
Используются во всех `AsyncValue.when(loading:, error:, data:)`, поэтому все экраны выглядят одинаково.

**screens/tabs/home_tab.dart** — лента: `ListView.builder` (ленивый список: строятся только видимые
посты, нулевой элемент — истории). Pull-to-refresh и кнопка в AppBar запускают синхронизацию.
Если сети нет, показывается SnackBar, а лента остаётся, потому что она из базы. «Повторить» при ошибке
делает `ref.invalidate(feedPostsProvider)`, и провайдер пересоздаётся.

**screens/home_screen/state/create_post_controller.dart** — AsyncNotifier формы:
`submit()` берёт текущего пользователя и вызывает `repository.createPost`. Ошибка валидации
попадает в state и показывается под формой. Виджет только собирает текст.

**screens/create_post/create_post_screen.dart** — четвёртый экран: ссылка на картинку (необязательна,
есть превью) и подпись. После сохранения поля очищаются и открывается лента, где новый пост первый
(сортировка по `created_at DESC`).

**core/lifecycle/app_lifecycle_observer.dart** — `AppLifecycleListener` (аналог onResume/onPause
у Activity). При возврате в приложение лента обновляется, пауза и возврат пишутся в лог
(`[lifecycle] ...` в консоли). После первого кадра делаем первую синхронизацию и спрашиваем
разрешение на уведомления.

**Поворот экрана:** всё состояние лежит в Riverpod-провайдерах и в базе, а не в виджетах.
Кроме того, в AndroidManifest у Activity уже есть `configChanges="orientation|screenSize..."`,
поэтому Activity при повороте не пересоздаётся: текст в формах и позиция скролла сохраняются.

## Этап 4. Навигация go_router

**core/router/app_router.dart** — все маршруты. `/splash` и `/login` находятся вне нижнего бара.
`StatefulShellRoute` — 5 вкладок, у каждой свой стек, состояние вкладки сохраняется при переключении.
Как контейнер вкладок оставлен наш `AnimatedIndexedStack` (`navigatorContainerBuilder`), поэтому
анимация переключения сохранилась. `/post/:id` — маршрут с параметром, открывается поверх вкладок
через `context.push`, и системная кнопка «назад» возвращает в ленту.
`redirect` вызывается заново при каждом изменении авторизации (`refreshListenable`).

**screens/auth/auth_gate.dart** — раньше это был виджет, выбиравший экран входа или главный экран.
Теперь то же поведение реализовано через redirect, а решение вынесено в чистую функцию
`authRedirect()`: её легко покрыть unit-тестом. Здесь же `SplashScreen`, пока читается сессия.

**screens/main_screen.dart** — каркас с нижним баром. Получает `StatefulNavigationShell` от
go_router и вызывает `goBranch(index)`. Повторный тап по активной вкладке возвращает её к началу.
Иконки строятся через `AnimatedBottomNavigationBar.builder`, и каждая обёрнута в `Semantics`
с подписью («Лента», «Профиль»...) и флагом `selected`: экранный диктор TalkBack читает,
какая это вкладка и выбрана ли она. Обычный конструктор с `icons:` подписей не поддерживает.

**screens/post_detail/post_detail_screen.dart** — экран деталей: пост целиком (без обрезки текста),
комментарии и поле ввода. Данные берутся из базы по id через `postProvider(id)`, поэтому экран
работает офлайн. Есть все три состояния, «Пост не найден» — это empty state.

**screens/content/post_widget.dart** — тап по фото открывает детали, двойной тап ставит лайк.
`Hero` анимирует фото при переходе. У иконок есть tooltip (их читает TalkBack).

**screens/content/comment_composer.dart** — поле комментария, вынесенное из шторки, чтобы
использовать его и в `comments_sheet.dart`, и на экране деталей без дублирования кода.

## Этап 5. WorkManager и уведомления

**core/background/background_sync.dart** — `callbackDispatcher` — точка входа фоновой задачи.
Она top-level и с `@pragma('vm:entry-point')`, иначе release-сборка её выкинет. В фоне нет дерева
Riverpod, поэтому зависимости собираются вручную теми же классами (Dio, PostsApi, LocalDataService,
PostsRepository). После синхронизации показывается уведомление. `BackgroundSyncScheduler.init()`
регистрирует периодическую задачу (каждые 15 минут, это минимум Android, только при наличии сети),
а `runOnceNow()` — разовую для демонстрации на защите.

**core/background/notification_service.dart** — обёртка над flutter_local_notifications: канал
уведомлений, показ сообщения и запрос разрешения `POST_NOTIFICATIONS`. На Android 13+ (API 33)
это разрешение спрашивается во время работы, на старых версиях оно есть сразу.

**android/app/src/main/AndroidManifest.xml** — добавлены разрешения `INTERNET` и `POST_NOTIFICATIONS`.

**android/app/build.gradle.kts** — включён core library desugaring. Этого требует
flutter_local_notifications (он использует java.time на старых Android).

## Этап 6. Тесты

**test/helpers/fakes.dart** — написанные вручную фейки `FakePostsApi` (возвращает посты или
бросает ошибку, как без сети) и `FakeLocalDataService` (списки в памяти). Mocktail не нужен:
фейки проще читать и объяснять.

**test/unit/posts_repository_test.dart** — 5 тестов репозитория: маппинг API → база (остаток от деления),
сохранение всех постов, ошибка сети не трогает базу, пустая подпись отклоняется, без ссылки берётся picsum.

**test/unit/notifiers_test.dart** — ThemeController (по умолчанию «система», сохранение, восстановление)
и FeedSyncController (успех → число постов, нет сети → error). Зависимости подменяются через
`ProviderContainer(overrides: ...)`.

**test/unit/auth_redirect_test.dart** — 3 теста логики редиректа (splash / login / лента).

**test/widget/screens_test.dart** — 6 widget-тестов: ErrorView и кнопка «Повторить», лента в
состояниях loading / empty / error / data (поток подменён через `overrideWith`), валидация формы
создания поста. `retry: null` выключает авто-повтор Riverpod 3, иначе в тесте остались бы таймеры.

## Принятые решения

- **Схема БД не менялась**: посты из API хранятся в той же таблице `posts` с id `api-N`, свои посты с id `local-<время>`. Поэтому миграция не понадобилась.
- **API-пользователи** сопоставляются с 10 сид-пользователями по остатку от деления, а не создаются заново: это проще и не ломает внешние ключи.
- **Удалён `lib/future_dart_example.dart`**: это был учебный пример с лабораторной (не часть приложения), из-за его `print()` `flutter analyze` выдавал бы замечания.
- **Вкладки «Поиск» и «Активность»** остались заглушками: они не входят в обязательные требования.
- **Mocktail не добавлен**: хватает ручных фейков.

## Возможные вопросы на защите

- *Почему Riverpod, а не setState/Provider?* — Состояние нужно нескольким экранам; Riverpod даёт DI (провайдеры как Hilt-модули), подмену зависимостей в тестах (`overrides`) и `AsyncValue` для loading/error/data.
- *Зачем репозиторий?* — Чтобы state-слой не знал, откуда данные (сеть или база). Это даёт offline-first и тестирование с фейками.
- *Что будет без интернета?* — Лента, детали, лайки, комментарии и создание поста работают из базы; синхронизация покажет SnackBar «Нет сети»; картинки, которые уже смотрели, берутся из кэша.
- *Почему WorkManager, а не Timer?* — Timer умирает вместе с приложением, а WorkManager запускает задачу, даже когда приложение закрыто, и учитывает ограничения (только при наличии сети).
- *Как хранится пароль?* — Только SHA-256 от «соль + пароль», соль случайная для каждого пользователя.
