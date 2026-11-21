import 'package:android_dev/screens/auth/auth_screen.dart';
import 'package:android_dev/screens/home_screen/state/auth_controller.dart';
import 'package:android_dev/screens/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    return auth.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Ошибка: $e'))),
      data: (user) => user == null ? const AuthScreen() : const MainScreen(),
    );
  }
}