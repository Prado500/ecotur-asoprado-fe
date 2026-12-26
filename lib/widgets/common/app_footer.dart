import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import 'app_content.dart';
import 'app_logo.dart';

/// The foot of every page of the frame: the logo on its plate and what the
/// client is, over the dark green.
///
/// It carries no phone, e-mail or address: there is none to give yet.
class AppFooter extends StatelessWidget {
  /// Creates the foot.
  const AppFooter({super.key});

  static const double _logoHeight = 40;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.forest,
      // The green reaches the bottom edge of the window; only the content
      // keeps clear of the system bar of a phone.
      child: SafeArea(
        top: false,
        child: AppContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Row(
              children: [
                const AppLogo(height: _logoHeight),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ecotur ASOPRADO',
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.onForest,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Paquetes turísticos de ASOPRADO en Prado, Tolima.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.onForestMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
