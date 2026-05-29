import 'package:flutter/material.dart';

import 'app_bottom_navigation.dart';

class AppSideNavigation extends StatelessWidget {
  const AppSideNavigation({
    required this.currentTab,
    required this.onTap,
    super.key,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.white,
      child: Container(
        width: 88,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: colorScheme.outlineVariant)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 16,
              offset: Offset(4, 0),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'AC',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _SideNavItem(
                icon: Icons.home_rounded,
                label: 'Главная',
                isActive: currentTab == AppTab.home,
                onTap: () => onTap(AppTab.home),
              ),
              _SideNavItem(
                icon: Icons.grid_view_rounded,
                label: 'Каталог',
                isActive: currentTab == AppTab.catalog,
                onTap: () => onTap(AppTab.catalog),
              ),
              _SideNavItem(
                icon: Icons.groups_rounded,
                label: 'Вместе',
                isActive: currentTab == AppTab.together,
                onTap: () => onTap(AppTab.together),
              ),
              _SideNavItem(
                icon: Icons.person_rounded,
                label: 'Профиль',
                isActive: currentTab == AppTab.profile,
                onTap: () => onTap(AppTab.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isActive ? colorScheme.primary : colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? colorScheme.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
