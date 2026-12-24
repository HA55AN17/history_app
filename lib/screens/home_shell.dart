import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'quiz_intro_screen.dart';
import 'sites_screen.dart';
import 'video_screen.dart';

/// الهيكل الرئيسي: شريط تنقّل سفلي على الهاتف، وشريط جانبي على الشاشات العريضة.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = [
    'ذاكرة المكان',
    'مواقع الأردن الأثرية',
    'التراث بالفيديو',
    'لعبة التاريخ',
  ];

  static const _destinations = [
    (Icons.home_outlined, Icons.home, 'الرئيسية'),
    (Icons.account_balance_outlined, Icons.account_balance, 'المواقع'),
    (Icons.play_circle_outline, Icons.play_circle, 'فيديو'),
    (Icons.quiz_outlined, Icons.quiz, 'اللعبة'),
  ];

  void _go(int i) => setState(() => _index = i);

  Widget _page() {
    switch (_index) {
      case 0:
        return HomeScreen(onNavigate: _go);
      case 1:
        return const SitesScreen();
      case 2:
        // لا نستخدم IndexedStack حتى يتوقف الفيديو عند مغادرة التبويب.
        return const VideoScreen();
      default:
        return const QuizIntroScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _go,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in _destinations)
                      NavigationRailDestination(
                        icon: Icon(d.$1),
                        selectedIcon: Icon(d.$2),
                        label: Text(d.$3),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _page()),
              ],
            )
          : _page(),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _go,
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(
                    icon: Icon(d.$1),
                    selectedIcon: Icon(d.$2),
                    label: d.$3,
                  ),
              ],
            ),
    );
  }
}
