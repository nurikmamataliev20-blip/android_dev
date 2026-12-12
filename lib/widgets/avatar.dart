import "package:android_dev/widgets/app_network_image.dart";
import "package:flutter/material.dart";

/// Круглая аватарка с кэшированием картинки.
class Avatar extends StatelessWidget {
  final String imageUrl;
  final double radius;
  final String? label;

  const Avatar({super.key, required this.imageUrl, this.radius = 20, this.label});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: AppNetworkImage(
        url: imageUrl,
        width: radius * 2,
        height: radius * 2,
        semanticLabel: label == null ? 'Аватар' : 'Аватар $label',
      ),
    );
  }
}
