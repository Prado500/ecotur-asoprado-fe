import 'package:flutter/material.dart';
import '../../screens/admin_dashboard_screen.dart';
import '../../screens/admin_kanban_screen.dart';
import '../common/app_nav_bar.dart';

/// The bottom bar of the administrator: home, packages, users and settings.
///
/// It owns the four destinations and what each one does; [AppNavBar] paints
/// them. Each destination replaces the current screen, and the one the
/// administrator is already in does nothing. Settings has no screen yet, so
/// it is shown and does nothing.
class AdminBottomNavBar extends StatelessWidget {
  /// Position of the section the administrator is in: 0 home, 1 packages,
  /// 2 users and 3 settings.
  final int currentIndex;

  /// Creates the administrator bar with the destination at [currentIndex]
  /// marked.
  const AdminBottomNavBar({super.key, required this.currentIndex});

  static const int _homeIndex = 0;
  static const int _packagesIndex = 1;
  static const int _usersIndex = 2;

  @override
  Widget build(BuildContext context) {
    return AppNavBar(
      currentIndex: currentIndex,
      items: [
        AppNavItem(
          icon: Icons.home_outlined,
          label: 'Inicio',
          onTap: () {
            if (currentIndex != _homeIndex) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminDashboardScreen(),
                ),
              );
            }
          },
        ),
        AppNavItem(
          icon: Icons.inventory_2_outlined,
          label: 'Paquetes',
          onTap: () {
            if (currentIndex != _packagesIndex) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const AdminKanbanScreen(entityType: 'paquetes'),
                ),
              );
            }
          },
        ),
        AppNavItem(
          icon: Icons.people_outlined,
          label: 'Usuarios',
          onTap: () {
            if (currentIndex != _usersIndex) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const AdminKanbanScreen(entityType: 'usuarios'),
                ),
              );
            }
          },
        ),
        const AppNavItem(icon: Icons.settings_outlined, label: 'Ajustes'),
      ],
    );
  }
}
