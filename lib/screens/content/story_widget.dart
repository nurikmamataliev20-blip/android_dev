import "package:android_dev/screens/home_screen/models/story_model.dart";
import "package:android_dev/widgets/app_network_image.dart";
import "package:android_dev/widgets/avatar.dart";
import "package:flutter/material.dart";

class StoryWidget extends StatelessWidget {
  final StoryModel story;
  const StoryWidget({super.key, required this.story});

  void _openStory(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Theme.of(context).colorScheme.scrim,
        insetPadding: const EdgeInsets.all(16),
        child: AppNetworkImage(
          url: story.imageUrl,
          semanticLabel: 'История ${story.username}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => _openStory(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [scheme.primary, scheme.tertiary],
                ),
              ),
              child: Avatar(imageUrl: story.avatarUrl, radius: 30, label: story.username),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 64,
              child: Text(
                story.username,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}