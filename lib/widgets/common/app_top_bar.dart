import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/labels.dart';
import '../../utils/responsive_helper.dart';
import 'app_button.dart';
import 'app_content.dart';
import 'app_logo.dart';

/// One of the five places of the administration, in the order the bar has
/// them: its name, its icon and its address, written once for the bar and for
/// the home of the administration.
enum AdminSection {
  /// The home of the administration.
  panel('Panel', Icons.dashboard_outlined, AppRoutes.admin),

  /// The reservations of every tourist, and the page of each one.
  reservations('Reservas', Icons.event_outlined, AppRoutes.adminReservations),

  /// The board of packages.
  packages('Paquetes', Icons.inventory_2_outlined, AppRoutes.adminPackages),

  /// The board of users.
  users('Usuarios', Icons.people_outlined, AppRoutes.adminUsers),

  /// The audit log.
  audit('Auditoría', Icons.history_outlined, AppRoutes.adminAudit);

  const AdminSection(this.label, this.icon, this.address);

  /// What the person reads.
  final String label;

  /// The icon beside the [label].
  final IconData icon;

  /// Where it leads: one of the addresses of [AppRoutes].
  final String address;
}

/// The bar at the top of every page of the frame: the logo of the client,
/// "Experiencias" and the account, always in that order. It is as tall at
/// every width, and so is its logo. A page that asks for one thing leaves
/// the logo alone, and one of the administration carries its five places
/// where the others have "Experiencias".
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
    this.adminSection,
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

  /// The place of the administration the page belongs to, which the bar
  /// marks among the five, or `null` for any other page.
  final AdminSection? adminSection;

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
    final adminSection = this.adminSection;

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
                    child: adminSection == null
                        ? _ExperiencesLink(
                            categories: categories,
                            onCategorySelected: onCategorySelected,
                          )
                        : _AdminPlaces(current: adminSection, isWide: isWide),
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

/// The five places of the administration, with the one the page belongs to
/// marked.
///
/// On a desktop they are written out if the five fit whole in the room the
/// logo and the account leave. If they do not (the narrowest desktop with
/// large text) and on a phone, they go in a menu, which is named in words if
/// its name fits and is an icon if it does not. So none is ever cut.
class _AdminPlaces extends StatelessWidget {
  const _AdminPlaces({required this.current, required this.isWide});

  final AdminSection current;
  final bool isWide;

  static const String _menuLabel = 'Administración';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth;
        var writtenOut = 0.0;
        for (final section in AdminSection.values) {
          writtenOut += _BarLink.widthOf(context, section.label);
        }
        if (isWide && writtenOut <= room) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final section in AdminSection.values)
                _MarkedWhenSelected(
                  isSelected: section == current,
                  child: _BarLink(
                    key: ValueKey<String>('admin_place_${section.name}'),
                    label: section.label,
                    isCurrent: section == current,
                    onPressed: () => context.go(section.address),
                  ),
                ),
            ],
          );
        }

        final nameFits =
            _BarLink.widthOf(context, _menuLabel, opensMenu: true) <= room;
        return MenuAnchor(
          menuChildren: [
            for (final section in AdminSection.values)
              _MarkedWhenSelected(
                isSelected: section == current,
                child: MenuItemButton(
                  key: ValueKey<String>('admin_place_${section.name}'),
                  leadingIcon: Icon(section.icon),
                  trailingIcon: section == current
                      ? const Icon(Icons.check_outlined)
                      : null,
                  onPressed: () => context.go(section.address),
                  child: Text(section.label),
                ),
              ),
          ],
          builder: (context, controller, _) => nameFits
              ? _BarLink(
                  key: const Key('admin_menu'),
                  label: _menuLabel,
                  opensMenu: true,
                  onPressed: () => _toggleMenu(controller),
                )
              : _BarIconButton(
                  key: const Key('admin_menu'),
                  tooltip: _menuLabel,
                  icon: Icons.menu_outlined,
                  onPressed: () => _toggleMenu(controller),
                ),
        );
      },
    );
  }
}

/// Has a screen reader say that the control inside is the selected one.
class _MarkedWhenSelected extends StatelessWidget {
  const _MarkedWhenSelected({required this.isSelected, required this.child});

  final bool isSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(selected: isSelected, child: child),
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
/// arrow after it when it opens a menu. The one the page belongs to is blue
/// and has a line under it, so the colour is not what tells it apart.
class _BarLink extends StatelessWidget {
  const _BarLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.opensMenu = false,
    this.isCurrent = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool opensMenu;
  final bool isCurrent;

  static const TextStyle _textStyle = AppTextStyles.bodySmallStrong;

  /// Space at each side of the label, inside the control.
  static const double _sidePadding = AppSpacing.sm;

  /// Thickness of the line under the current destination.
  static const double _currentLineWidth = 2;

  /// How wide a destination without an icon is when its [label] is whole, at
  /// the text size the person asked the system for.
  static double widthOf(
    BuildContext context,
    String label, {
    bool opensMenu = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: _textStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final textWidth = painter.width.ceilToDouble();
    painter.dispose();
    final arrowWidth = opensMenu ? AppSpacing.xxs + AppSizes.icon : 0;
    return textWidth + arrowWidth + 2 * _sidePadding;
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: isCurrent ? AppColors.info : AppColors.ink,
        textStyle: _textStyle,
        padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSizes.icon),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: isCurrent
                ? DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.info,
                          width: _currentLineWidth,
                        ),
                      ),
                    ),
                    child: text,
                  )
                : text,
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
    super.key,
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
