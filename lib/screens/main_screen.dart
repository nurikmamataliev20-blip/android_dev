import "package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart";
import "package:flutter/material.dart";
import "package:go_router/go_router.dart";

/// Каркас с нижним баром. Сами вкладки создаёт go_router (StatefulShellRoute),
/// здесь только бар и переключение веток.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Иконка и подпись каждой вкладки. Подпись читает экранный диктор TalkBack.
  static const _tabs = [
    (icon: Icons.home, label: 'Лента'),
    (icon: Icons.search, label: 'Поиск'),
    (icon: Icons.add_box, label: 'Новый пост'),
    (icon: Icons.favorite_border, label: 'Активность'),
    (icon: Icons.person_outline, label: 'Профиль'),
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
      // builder вместо icons: так у каждой иконки есть подпись для доступности
      bottomNavigationBar: AnimatedBottomNavigationBar.builder(
        itemCount: _tabs.length,
        activeIndex: navigationShell.currentIndex,
        gapLocation: GapLocation.none,
        backgroundColor: scheme.surfaceContainer,
        onTap: _onTap,
        tabBuilder: (index, isActive) => Semantics(
          label: _tabs[index].label,
          button: true,
          selected: isActive,
          excludeSemantics: true,
          child: Icon(
            _tabs[index].icon,
            size: 24,
            color: isActive ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
