import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../utils/labels.dart';
import '../../utils/responsive_helper.dart';
import 'app_button.dart';
import 'app_content.dart';
import 'app_logo.dart';

/// The bar at the top of every page of the frame: the logo of the client,
/// "Experiencias" and the account, always in that order. It is as tall at
/// every width, and so is its logo. A page that asks for one thing leaves
/// the logo alone.
///
/// From 900 px the account is written out; below, it is the person icon,
/// with and without a session, so the three fit in one line of a phone
/// without a drawer or a bottom bar. It only paints and navigates: what the
/// account offers is decided by whoever builds it (the frame asks its
/// ViewModel).
class AppTopBar extends StatelessWidget {
  /// Creates the bar.
  const AppTopBar({
    super.key,
    required this.isSignedIn,
    required this.canOpenAdminPanel,
    required this.onSignOut,
    this.showsNavigation = true,
    this.categories = const [],
    this.onCategorySelected,
  });

  /// Whether someone is signed in: the account offers the sign-in without a
  /// session, and the profile and the way out with one.
  final bool isSignedIn;

  /// Whether the account also offers the way to the administrator home.
  /// Whoever is signed in and is not offered it is a tourist, and gets the
  /// way to their reservations instead.
  final bool canOpenAdminPanel;

  /// Closes the session; the bar does not know how.
  final VoidCallback onSignOut;

  /// Whether "Experiencias" and the account go beside the logo. Without them
  /// the logo, which leads to the cover, is all the bar offers.
  final bool showsNavigation;

  /// The categories "Experiencias" lists, as the API names them. Empty when
  /// the page does not have them.
  final List<String> categories;

  /// Shows the packages of a category, or all of them with `null`. A page
  /// that does not hold the catalog leaves it out, and "Experiencias" then
  /// leads to the cover, where the catalog is.
  final ValueChanged<String?>? onCategorySelected;

  /// Height of the bar at every width. A phone has the bar of a desktop, so
  /// the logo is not made smaller there and the word inside it keeps its
  /// size.
  static const double _height = 88;

  /// Height of the logo at every width.
  static const double _logoHeight = 64;

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveHelper.isDesktop(context);

    return Material(
      color: AppColors.surface,
      shape: const Border(bottom: BorderSide(color: AppColors.line)),
      child: AppContent(
        child: SizedBox(
          height: _height,
          child: Row(
            children: [
              const _HomeLink(logoHeight: _logoHeight),
              if (showsNavigation) ...[
                const SizedBox(width: AppSpacing.xs),
                // Takes what the logo and the account leave, so a narrow
                // window shortens this label instead of overflowing.
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _ExperiencesLink(
                      categories: categories,
                      onCategorySelected: onCategorySelected,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                _Account(
                  isWide: isWide,
                  isSignedIn: isSignedIn,
                  canOpenAdminPanel: canOpenAdminPanel,
                  onSignOut: onSignOut,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens or closes the menu of [controller].
void _toggleMenu(MenuController controller) {
  if (controller.isOpen) {
    controller.close();
  } else {
    controller.open();
  }
}

/// The logo, which leads to the cover from any page.
class _HomeLink extends StatelessWidget {
  const _HomeLink({required this.logoHeight});

  final double logoHeight;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Inicio',
      child: Stack(
        children: [
          AppLogo(height: logoHeight),
          // The plate is opaque: the ink goes over it, so the hover and
          // the keyboard focus can be seen.
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: AppRadii.card,
                onTap: () => context.go(AppRoutes.home),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Experiencias": the categories that have packages, and the way to each.
///
/// With categories it opens a menu with all of them. Without them (the
/// catalog is loading, failed or is empty) it shows the whole catalog. On a
/// page that does not hold the catalog it leads to the cover.
class _ExperiencesLink extends StatelessWidget {
  const _ExperiencesLink({
    required this.categories,
    required this.onCategorySelected,
  });

  final List<String> categories;
  final ValueChanged<String?>? onCategorySelected;

  static const String _label = 'Experiencias';

  @override
  Widget build(BuildContext context) {
    final onSelected = onCategorySelected;

    if (onSelected == null) {
      return _BarLink(
        label: _label,
        onPressed: () => context.go(AppRoutes.home),
      );
    }
    if (categories.isEmpty) {
      return _BarLink(label: _label, onPressed: () => onSelected(null));
    }

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          onPressed: () => onSelected(null),
          child: const Text('Todas las experiencias'),
        ),
        for (final category in categories)
          MenuItemButton(
            onPressed: () => onSelected(category),
            child: Text(categoryLabel(category)),
          ),
      ],
      builder: (context, controller, _) => _BarLink(
        label: _label,
        opensMenu: true,
        onPressed: () => _toggleMenu(controller),
      ),
    );
  }
}

/// The account: the sign-in without a session; with one, a menu with the
/// administrator home for whoever has one or the reservations of a tourist,
/// the profile and the way out.
///
/// As an icon it is the same one in both cases. Without a session it leads
/// straight to the sign-in and is named after it, for a screen reader and
/// in its tooltip.
class _Account extends StatelessWidget {
  const _Account({
    required this.isWide,
    required this.isSignedIn,
    required this.canOpenAdminPanel,
    required this.onSignOut,
  });

  final bool isWide;
  final bool isSignedIn;
  final bool canOpenAdminPanel;
  final VoidCallback onSignOut;

  static const String _signInLabel = 'Iniciar sesión';
  static const String _accountLabel = 'Mi cuenta';

  @override
  Widget build(BuildContext context) {
    if (!isSignedIn) {
      // Pushed, not gone to: the sign-in stands over the page the person is
      // on, and closing it leaves them there. Nothing is done with what it
      // gives back: the bar follows the session by itself.
      void openSignIn() => context.push(AppRoutes.login);

      // Below 900 px the account is the same person icon with and without
      // a session; its name says what a tap does.
      return isWide
          ? AppButton.secondary(label: _signInLabel, onPressed: openSignIn)
          : _BarIconButton(
              tooltip: _signInLabel,
              icon: Icons.person_outlined,
              onPressed: openSignIn,
            );
    }

    return MenuAnchor(
      menuChildren: [
        if (canOpenAdminPanel)
          MenuItemButton(
            leadingIcon: const Icon(Icons.dashboard_outlined),
            onPressed: () => context.go(AppRoutes.admin),
            child: const Text('Panel de administración'),
          )
        else
          // Only a tourist has reservations of their own.
          MenuItemButton(
            leadingIcon: const Icon(Icons.event_outlined),
            onPressed: () => context.go(AppRoutes.myReservations),
            child: const Text('Mis reservas'),
          ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.person_outlined),
          onPressed: () => context.go(AppRoutes.profile),
          child: const Text('Mi perfil'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.logout_outlined),
          onPressed: onSignOut,
          child: const Text('Cerrar sesión'),
        ),
      ],
      builder: (context, controller, _) => isWide
          ? _BarLink(
              label: _accountLabel,
              icon: Icons.person_outlined,
              opensMenu: true,
              onPressed: () => _toggleMenu(controller),
            )
          : _BarIconButton(
              tooltip: _accountLabel,
              icon: Icons.person_outlined,
              onPressed: () => _toggleMenu(controller),
            ),
    );
  }
}

/// A destination of the bar written out: dark text, like a title, with an
/// arrow after it when it opens a menu.
class _BarLink extends StatelessWidget {
  const _BarLink({
    required this.label,
    required this.onPressed,
    this.icon,
    this.opensMenu = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool opensMenu;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: AppColors.ink),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSizes.icon),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (opensMenu) ...[
            const SizedBox(width: AppSpacing.xxs),
            const Icon(Icons.expand_more_outlined, size: AppSizes.icon),
          ],
        ],
      ),
    );
  }
}

/// A destination of the bar as an icon, 48 px wide and tall; its name is in
/// the tooltip, which a screen reader also says.
class _BarIconButton extends StatelessWidget {
  const _BarIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon),
      color: AppColors.ink,
      constraints: const BoxConstraints(
        minWidth: AppSizes.touchTarget,
        minHeight: AppSizes.touchTarget,
      ),
      onPressed: onPressed,
    );
  }
}
