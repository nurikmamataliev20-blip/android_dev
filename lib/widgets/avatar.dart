import "package:flutter/material.dart";

class Avatar extends StatelessWidget {
  final String imageUrl;
  final double radius;
  final String? label;

  const Avatar({super.key, required this.imageUrl, this.radius = 20, this.label});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label == null ? 'Аватар' : 'Аватар $label',
      image: true,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        backgroundImage: NetworkImage(imageUrl),
      ),
    );
  }
}
