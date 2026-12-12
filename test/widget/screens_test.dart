import 'dart:async';

import 'package:android_dev/core/theme/app_theme.dart';
import 'package:android_dev/screens/create_post/create_post_screen.dart';
import 'package:android_dev/screens/home_screen/models/post_model.dart';
import 'package:android_dev/screens/home_screen/state/feed_controller.dart';
import 'package:android_dev/screens/tabs/home_tab.dart';
import 'package:android_dev/widgets/app_network_image.dart';
import 'package:android_dev/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

/// Оборачивает экран в ProviderScope с подменённой лентой и тему приложения.
Widget _app(Widget child, {Stream<List<PostModel>>? feed}) => ProviderScope(
      retry: (retryCount, error) => null, // без авто-повторов, иначе в тесте останутся таймеры
      overrides: [
        if (feed != null) feedPostsProvider.overrideWith((ref) => feed),
      ],
      child: MaterialApp(theme: AppTheme.light(), home: child),
    );

void main() {
  setUpAll(() => AppNetworkImage.loadImages = false); // в тестах нет сети

  testWidgets('ErrorView shows the message and calls onRetry', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ErrorView(message: 'Нет сети', onRetry: () => retried++)),
      ),
    );

    expect(find.text('Нет сети'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    expect(retried, 1);
  });

  testWidgets('HomeTab shows a loader while the feed is loading', (tester) async {
    final controller = StreamController<List<PostModel>>();
    addTearDown(controller.close);

    await tester.pumpWidget(_app(const HomeTab(), feed: controller.stream));

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('HomeTab shows the empty state for an empty feed', (tester) async {
    await tester.pumpWidget(_app(const HomeTab(), feed: Stream.value(const [])));
    await tester.pump();

    expect(find.text('Постов пока нет'), findsOneWidget);
  });

  testWidgets('HomeTab shows an error with Retry when the feed fails', (tester) async {
    await tester.pumpWidget(
      _app(const HomeTab(), feed: Stream.error(Exception('db is broken'))),
    );
    await tester.pump();

    expect(find.text('Не удалось загрузить ленту'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
  });

  testWidgets('HomeTab renders posts from the feed', (tester) async {
    await tester.pumpWidget(
      _app(
        const HomeTab(),
        feed: Stream.value([postModel('p1', caption: 'Утро в горах')]),
      ),
    );
    await tester.pump();

    expect(find.text('Утро в горах'), findsOneWidget);
    expect(find.text('anna'), findsWidgets);
  });

  testWidgets('CreatePostScreen validates an empty caption', (tester) async {
    await tester.pumpWidget(_app(const CreatePostScreen()));

    // кнопка ниже превью и ещё не построена: прокручиваем список, пока не появится
    await tester.scrollUntilVisible(
      find.text('Опубликовать'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Опубликовать'));
    await tester.pump();

    expect(find.text('Добавьте подпись'), findsOneWidget);
  });
}
