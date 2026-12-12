import 'package:android_dev/core/prefs/shared_prefs_provider.dart';
import 'package:android_dev/core/theme/theme_controller.dart';
import 'package:android_dev/data/repository/posts_repository.dart';
import 'package:android_dev/screens/home_screen/state/feed_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeController', () {
    Future<ProviderContainer> containerWith(Map<String, Object> prefsValues) async {
      SharedPreferences.setMockInitialValues(prefsValues);
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('defaults to system theme when nothing is saved', () async {
      final container = await containerWith({});
      expect(container.read(themeControllerProvider), ThemeMode.system);
    });

    test('setMode updates state and persists the choice', () async {
      final container = await containerWith({});

      await container.read(themeControllerProvider.notifier).setMode(ThemeMode.dark);

      expect(container.read(themeControllerProvider), ThemeMode.dark);
      final prefs = container.read(sharedPreferencesProvider);
      expect(prefs.getString(ThemeController.storageKey), 'dark');
    });

    test('restores the saved theme on start', () async {
      final container = await containerWith({ThemeController.storageKey: 'light'});
      expect(container.read(themeControllerProvider), ThemeMode.light);
    });
  });

  group('FeedSyncController', () {
    ProviderContainer containerWith(FakePostsApi api) {
      final container = ProviderContainer(
        overrides: [
          postsRepositoryProvider.overrideWithValue(
            PostsRepository(api: api, local: FakeLocalDataService()),
          ),
        ],
        retry: (retryCount, error) => null,
      );
      addTearDown(container.dispose);
      return container;
    }

    test('refresh ends in data with the number of synced posts', () async {
      final container = containerWith(FakePostsApi(posts: [postDto(1), postDto(2)]));

      expect(container.read(feedSyncControllerProvider).value, isNull);
      await container.read(feedSyncControllerProvider.notifier).refresh();

      expect(container.read(feedSyncControllerProvider).value, 2);
    });

    test('refresh ends in error when the API is unreachable', () async {
      final container = containerWith(FakePostsApi(error: Exception('offline')));

      await container.read(feedSyncControllerProvider.notifier).refresh();

      expect(container.read(feedSyncControllerProvider).hasError, isTrue);
    });
  });
}
