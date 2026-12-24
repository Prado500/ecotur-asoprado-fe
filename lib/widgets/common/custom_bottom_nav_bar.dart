import 'package:flutter/material.dart';
import '../../screens/profile_screen.dart';
import 'app_nav_bar.dart';

/// The bottom bar of the tourist: catalog, bookings, map and profile.
///
/// It owns the four destinations and what each one does; [AppNavBar] paints
/// them. Bookings and map have no screen yet, so they are shown and do
/// nothing.
class CustomBottomNavBar extends StatelessWidget {
  /// Position of the section the tourist is in: 0 catalog, 1 bookings, 2 map
  /// and 3 profile.
  final int currentIndex;

  /// Creates the tourist bar with the destination at [currentIndex] marked.
  const CustomBottomNavBar({super.key, required this.currentIndex});

  static const int _profileIndex = 3;

  @override
  Widget build(BuildContext context) {
    return AppNavBar(
      currentIndex: currentIndex,
      items: [
        const AppNavItem(icon: Icons.explore_outlined, label: 'Catálogo'),
        const AppNavItem(
          icon: Icons.confirmation_number_outlined,
          label: 'Reservas',
        ),
        const AppNavItem(icon: Icons.map_outlined, label: 'Mapa'),
        AppNavItem(
          icon: Icons.person_outlined,
          label: 'Perfil',
          onTap: () {
            if (currentIndex != _profileIndex) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            }
          },
        ),
      ],
    );
  }
}
