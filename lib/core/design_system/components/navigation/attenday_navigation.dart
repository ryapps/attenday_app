import 'package:material_ui/material_ui.dart';

import '../../tokens/app_colors.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AttendayAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AttendayAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.centerTitle = false,
  });

  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(AppDimensions.appBarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title),
    leading: leading,
    actions: actions,
    centerTitle: centerTitle,
    automaticallyImplyLeading: leading == null,
    titleSpacing: AppDimensions.appBarHorizontalPadding,
    toolbarHeight: AppDimensions.appBarHeight,
  );
}

class AttendayNavigationItem {
  const AttendayNavigationItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

class AttendayBottomNavigation extends StatelessWidget {
  const AttendayBottomNavigation({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<AttendayNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: onDestinationSelected,
    destinations: [
      for (final item in items)
        NavigationDestination(
          icon: Icon(item.icon),
          selectedIcon: item.selectedIcon == null
              ? null
              : Icon(item.selectedIcon),
          label: item.label,
        ),
    ],
  );
}

class OwnerBottomNavigation extends StatelessWidget {
  const OwnerBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) => AttendayBottomNavigation(
    selectedIndex: selectedIndex,
    onDestinationSelected: onDestinationSelected,
    items: const [
      AttendayNavigationItem(label: 'Beranda', icon: Icons.home_outlined),
      AttendayNavigationItem(label: 'Karyawan', icon: Icons.people_outline),
      AttendayNavigationItem(
        label: 'Jadwal',
        icon: Icons.calendar_month_outlined,
      ),
      AttendayNavigationItem(label: 'Lainnya', icon: Icons.more_horiz),
    ],
  );
}

class EmployeeBottomNavigation extends StatelessWidget {
  const EmployeeBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) => AttendayBottomNavigation(
    selectedIndex: selectedIndex,
    onDestinationSelected: onDestinationSelected,
    items: const [
      AttendayNavigationItem(label: 'Beranda', icon: Icons.home_outlined),
      AttendayNavigationItem(
        label: 'Jadwal',
        icon: Icons.calendar_month_outlined,
      ),
      AttendayNavigationItem(label: 'Absensi', icon: Icons.fact_check_outlined),
      AttendayNavigationItem(label: 'Profil', icon: Icons.person_outline),
    ],
  );
}

class AttendayTabNavigation extends StatelessWidget {
  const AttendayTabNavigation({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.space1),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Row(
      children: [
        for (var index = 0; index < tabs.length; index++)
          Expanded(
            child: Semantics(
              button: true,
              selected: index == selectedIndex,
              label: tabs[index],
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () => onSelected(index),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.buttonCompactHeight,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index == selectedIndex
                        ? AppColors.background
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space2,
                  ),
                  child: Text(
                    tabs[index],
                    style: AppTypography.labelMedium.copyWith(
                      color: index == selectedIndex
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
