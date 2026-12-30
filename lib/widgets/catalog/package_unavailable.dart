import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app_router.dart';
import '../../theme/app_dimens.dart';
import '../common/app_button.dart';
import '../common/app_content.dart';
import '../common/app_empty_state.dart';

/// What the page of a package paints when the catalog answered and the
/// package is not in it: that it is not available, and the way to the cover,
/// where the ones that are can be seen.
///
/// It does not say why: the catalog lists the active packages, and one that
/// is missing may have been deactivated or may never have existed.
class PackageUnavailable extends StatelessWidget {
  /// Creates the state of a package that is not in the catalog.
  const PackageUnavailable({super.key});

  @override
  Widget build(BuildContext context) {
    return AppContent(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppEmptyState(
              message: 'Este paquete no está disponible.',
              icon: Icons.travel_explore_outlined,
            ),
            AppButton.secondary(
              key: const Key('package_unavailable_home'),
              label: 'Ver todas las experiencias',
              onPressed: () => context.go(AppRoutes.home),
            ),
          ],
        ),
      ),
    );
  }
}
