import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AdaptiveDestination {
  const AdaptiveDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.body,
    this.earnIndex = 1,
  }) : assert(destinations.length >= 2);

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AdaptiveDestination> destinations;
  final Widget body;
  final int earnIndex;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              labelType: NavigationRailLabelType.selected,
              backgroundColor: AppColors.background,
              indicatorColor: AppColors.primaryContainer,
              selectedIconTheme: const IconThemeData(color: AppColors.primary),
              selectedLabelTextStyle: const TextStyle(color: AppColors.primary),
              unselectedIconTheme: const IconThemeData(
                color: AppColors.onBackground,
              ),
              unselectedLabelTextStyle: const TextStyle(
                color: AppColors.onBackground,
              ),
              destinations: destinations
                  .map(
                    (destination) => NavigationRailDestination(
                      icon: _destinationIcon(destination, false),
                      selectedIcon: _destinationIcon(destination, true),
                      label: Text(destination.label),
                    ),
                  )
                  .toList(growable: false),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.outline,
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        backgroundColor: AppColors.background,
        indicatorColor: AppColors.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: destinations
            .map(
              (destination) => NavigationDestination(
                icon: _destinationIcon(destination, false),
                selectedIcon: _destinationIcon(destination, true),
                label: destination.label,
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  Widget _destinationIcon(AdaptiveDestination destination, bool selected) {
    final icon = selected && destination.selectedIcon != null
        ? destination.selectedIcon!
        : destination.icon;

    if (destination == destinations[earnIndex]) {
      return Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: AppColors.onPrimary, size: 22),
      );
    }

    return Icon(icon);
  }
}
