import 'package:flutter/material.dart';

import '../../../features/catalog/presentation/pages/catalog_page.dart';
import '../../../features/home/presentation/pages/home_page.dart';
import '../../../features/profile/presentation/pages/profile_page.dart';
import '../../../features/together/presentation/pages/together_page.dart';
import '../widgets/app_bottom_navigation.dart';

class AppShellPage extends StatefulWidget {
  const AppShellPage({super.key});

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  AppTab _currentTab = AppTab.home;
  late final PageController _pageController;

  late final List<Widget> _pages = const [
    HomePage(),
    CatalogPage(),
    TogetherPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentTab.index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleTabChange(AppTab tab) {
    if (_currentTab == tab) {
      return;
    }

    setState(() {
      _currentTab = tab;
    });

    _pageController.animateToPage(
      tab.index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _handlePageChanged(int index) {
    final nextTab = AppTab.values[index];
    if (nextTab == _currentTab) {
      return;
    }

    setState(() {
      _currentTab = nextTab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _handlePageChanged,
        children: _pages,
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentTab: _currentTab,
        onTap: _handleTabChange,
      ),
    );
  }
}
