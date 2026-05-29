import 'package:flutter/material.dart';

enum AppTab { home, catalog, together, profile }

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    required this.currentTab,
    required this.onTap,
    super.key,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 20,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              Expanded(
                child: _NavigationItem(
                  icon: Icons.home_rounded,
                  label: 'Главная',
                  isActive: currentTab == AppTab.home,
                  onTap: () => onTap(AppTab.home),
                ),
              ),
              Expanded(
                child: _NavigationItem(
                  icon: Icons.grid_view_rounded,
                  label: 'Каталог',
                  isActive: currentTab == AppTab.catalog,
                  onTap: () => onTap(AppTab.catalog),
                ),
              ),
              Expanded(
                child: _NavigationItem(
                  icon: Icons.groups_rounded,
                  label: 'Вместе',
                  isActive: currentTab == AppTab.together,
                  onTap: () => onTap(AppTab.together),
                ),
              ),
              Expanded(
                child: _NavigationItem(
                  icon: Icons.person_rounded,
                  label: 'Профиль',
                  isActive: currentTab == AppTab.profile,
                  onTap: () => onTap(AppTab.profile),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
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

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
