import "package:android_dev/screens/content/post_widget.dart";
import "package:android_dev/screens/content/stories_list.dart";
import "package:android_dev/screens/home_screen/providers/post_providers.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider);
    final postCount = ref.watch(postsProvider.select((posts) => posts.length));

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(title: const Text('Instagram')),
      body: Column(
        children: [
          StoriesList(stories: stories),
          Expanded(
            child: ListView.builder(
              itemCount: postCount,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.all(4.0),
                child: PostWidget(index: index),
              ),
            ),
          ),
        ],
      ),
    );
  }
}