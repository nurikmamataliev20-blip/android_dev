import 'package:android_dev/core/db/app_database.dart';
import 'package:android_dev/screens/auth/auth_gate.dart';
import 'package:android_dev/screens/auth/auth_screen.dart';
import 'package:android_dev/screens/create_post/create_post_screen.dart';
import 'package:android_dev/screens/home_screen/state/auth_controller.dart';
import 'package:android_dev/screens/main_screen.dart';
import 'package:android_dev/screens/post_detail/post_detail_screen.dart';
import 'package:android_dev/screens/tabs/home_tab.dart';
import 'package:android_dev/screens/tabs/placeholder_tab.dart';
import 'package:android_dev/screens/tabs/profile_tab.dart';
import 'package:android_dev/widgets/animated_indexed_stack.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Навигация приложения.
/// - /splash, /login — вне нижнего бара;
/// - 5 вкладок в StatefulShellRoute: у каждой свой стек экранов, состояние сохраняется;
/// - /post/:id — экран деталей с параметром, открывается поверх вкладок, «назад» работает.
final routerProvider = Provider<GoRouter>((ref) {
  // GoRouter заново вызывает redirect, когда меняется refreshListenable.
  final authState = ValueNotifier<AsyncValue<User?>>(const AsyncLoading());
  ref.listen<AsyncValue<User?>>(
    authControllerProvider,
    (_, next) => authState.value = next,
    fireImmediately: true,
  );

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/feed',
    refreshListenable: authState,
    redirect: (context, state) {
      final auth = authState.value;
      return authRedirect(
        isLoading: auth.isLoading && !auth.hasValue,
        isLoggedIn: auth.value != null,
        location: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const AuthScreen()),
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            MainScreen(navigationShell: navigationShell),
        // свой контейнер вкладок: анимированное переключение + сохранение состояния
        navigatorContainerBuilder: (context, navigationShell, children) =>
            AnimatedIndexedStack(index: navigationShell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/feed', builder: (context, state) => const HomeTab())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) =>
                    const PlaceholderTab(title: 'Поиск', icon: Icons.search),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/create',
                builder: (context, state) =>
                    CreatePostScreen(onCreated: () => context.go('/feed')),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                builder: (context, state) =>
                    const PlaceholderTab(title: 'Активность', icon: Icons.favorite_border),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (context, state) => const ProfileTab())],
          ),
        ],
      ),
      GoRoute(
        path: '/post/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => PostDetailScreen(postId: state.pathParameters['id']!),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authState.dispose();
  });
  return router;
});
