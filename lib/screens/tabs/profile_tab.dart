import 'package:android_dev/screens/home_screen/state/auth_controller.dart';
import 'package:android_dev/widgets/avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: user == null
            ? const SizedBox.shrink()
            : Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Avatar(
              imageUrl: user.avatarUrl ?? 'https://i.pravatar.cc/100?u=${user.nickname}',
              radius: 48,
            ),
            const SizedBox(height: 16),
            Text(
              user.nickname,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(user.email, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ref.read(authControllerProvider.notifier).logout(),
              icon: const Icon(Icons.logout),
              label: const Text('Выйти'),
            ),
          ],
        ),
      ),
    );
  }
}