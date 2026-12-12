import "package:android_dev/screens/create_post/create_post_screen.dart";
import "package:android_dev/screens/tabs/home_tab.dart";
import "package:android_dev/screens/tabs/placeholder_tab.dart";
import "package:android_dev/widgets/animated_indexed_stack.dart";
import "package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart";
import "package:flutter/material.dart";
import "package:android_dev/screens/tabs/profile_tab.dart";
class MainScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  static const _icons = [
    Icons.home,
    Icons.search,
    Icons.add_box,
    Icons.favorite_border,
    Icons.person_outline,
  ];
  static const _pages = [
    HomeTab(),
    PlaceholderTab(title: 'Search', icon: Icons.search),
    CreatePostScreen(),
    PlaceholderTab(title: 'Activity', icon: Icons.favorite_border),
    ProfileTab(),            // было PlaceholderTab(title: 'Profile', ...)
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      bottomNavigationBar: AnimatedBottomNavigationBar(
        icons: _icons,
        activeIndex: _currentIndex,
        gapLocation: GapLocation.none,
        backgroundColor: scheme.surfaceContainer,
        activeColor: scheme.primary,
        inactiveColor: scheme.onSurfaceVariant,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
      body: AnimatedIndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
    );
  }
}
