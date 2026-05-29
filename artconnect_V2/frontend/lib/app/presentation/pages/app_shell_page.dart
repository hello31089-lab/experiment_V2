import 'package:flutter/material.dart';

import '../../../core/layout/adaptive_page.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/network/art_connect_api_client.dart';
import '../../../features/catalog/presentation/pages/catalog_page.dart';
import '../../../features/home/presentation/pages/home_page.dart';
import '../../../features/profile/presentation/pages/profile_page.dart';
import '../../../features/together/presentation/pages/together_page.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/app_side_navigation.dart';

class AppShellPage extends StatefulWidget {
  const AppShellPage({required this.apiClient, this.onLogout, super.key});

  final ArtConnectApiClient apiClient;
  final VoidCallback? onLogout;

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  AppTab _currentTab = AppTab.home;
  late final PageController _pageController;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentTab.index);
    _pages = [
      HomePage(apiClient: widget.apiClient),
      CatalogPage(apiClient: widget.apiClient),
      TogetherPage(apiClient: widget.apiClient),
      ProfilePage(apiClient: widget.apiClient, onLogout: widget.onLogout),
    ];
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
    final width = viewportWidthOf(context);
    final useRail = AppBreakpoints.useNavigationRail(width);

    final content = AdaptivePage(
      child: PageView(
        controller: _pageController,
        onPageChanged: _handlePageChanged,
        children: _pages,
      ),
    );

    if (!useRail) {
      return Scaffold(
        body: content,
        bottomNavigationBar: AppBottomNavigation(
          currentTab: _currentTab,
          onTap: _handleTabChange,
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          AppSideNavigation(currentTab: _currentTab, onTap: _handleTabChange),
          Expanded(child: content),
        ],
      ),
    );
  }
}
