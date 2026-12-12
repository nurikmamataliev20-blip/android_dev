import 'package:flutter/material.dart';

/// Раньше AuthGate был виджетом, который выбирал AuthScreen или MainScreen.
/// Теперь это делает go_router через redirect, а логика вынесена в чистую функцию,
/// чтобы её можно было проверить unit-тестом.
///
/// Возвращает путь, куда надо перенаправить, или null, если остаёмся на месте.
String? authRedirect({
  required bool isLoading,
  required bool isLoggedIn,
  required String location,
}) {
  if (isLoading) return location == '/splash' ? null : '/splash';
  if (!isLoggedIn) return location == '/login' ? null : '/login';
  if (location == '/login' || location == '/splash') return '/feed';
  return null;
}

/// Показывается, пока читаем сохранённую сессию из shared_preferences.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(semanticsLabel: 'Загрузка')),
    );
  }
}
