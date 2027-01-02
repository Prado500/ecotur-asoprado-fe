import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app_router.dart';
import '../common/app_nav_bar.dart';

/// The bottom bar of the boards: home, packages, users and reservations.
///
/// It owns the four destinations and what each one does; [AppNavBar] paints
/// them. Each destination goes to its address, and the one the administrator
/// is already in does nothing. The pages inside the shared frame have the five
/// places of the administration in the top bar instead.
class AdminBottomNavBar extends StatelessWidget {
  /// Position of the section the administrator is in: 0 home, 1 packages,
  /// 2 users and 3 reservations.
  final int currentIndex;

  /// Creates the administrator bar with the destination at [currentIndex]
  /// marked.
  const AdminBottomNavBar({super.key, required this.currentIndex});

  static const int _homeIndex = 0;
  static const int _packagesIndex = 1;
  static const int _usersIndex = 2;
  static const int _reservationsIndex = 3;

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
              context.go(AppRoutes.admin);
            }
          },
        ),
        AppNavItem(
          icon: Icons.inventory_2_outlined,
          label: 'Paquetes',
          onTap: () {
            if (currentIndex != _packagesIndex) {
              context.go(AppRoutes.adminPackages);
            }
          },
        ),
        AppNavItem(
          icon: Icons.people_outlined,
          label: 'Usuarios',
          onTap: () {
            if (currentIndex != _usersIndex) {
              context.go(AppRoutes.adminUsers);
            }
          },
        ),
        AppNavItem(
          icon: Icons.event_outlined,
          label: 'Reservas',
          onTap: () {
            if (currentIndex != _reservationsIndex) {
              context.go(AppRoutes.adminReservations);
            }
          },
        ),
      ],
    );
  }
}
