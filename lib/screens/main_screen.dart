import "package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart";
import "package:flutter/material.dart";
import "package:go_router/go_router.dart";

/// Каркас с нижним баром. Сами вкладки создаёт go_router (StatefulShellRoute),
/// здесь только бар и переключение веток.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _icons = [
    Icons.home,
    Icons.search,
    Icons.add_box,
    Icons.favorite_border,
    Icons.person_outline,
  ];

  void _onTap(int index) {
    // повторный тап по активной вкладке возвращает её к корневому экрану
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AnimatedBottomNavigationBar(
        icons: _icons,
        activeIndex: navigationShell.currentIndex,
        gapLocation: GapLocation.none,
        backgroundColor: scheme.surfaceContainer,
        activeColor: scheme.primary,
        inactiveColor: scheme.onSurfaceVariant,
        onTap: _onTap,
      ),
    );
  }
}
