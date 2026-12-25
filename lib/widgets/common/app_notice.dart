import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// What a notice tells: something to know, something that went well or
/// something that went wrong.
enum AppNoticeType {
  /// Something the user should know.
  info,

  /// Something that went well.
  success,

  /// Something that went wrong.
  error,
}

/// A notice painted inside a page, and the body of the floating notices of
/// `UIHelpers.showSnackBar`.
///
/// Each type has its own icon besides its colour, so the colour is never the
/// only signal.
class AppNotice extends StatelessWidget {
  /// What the notice says.
  final String message;

  /// Optional line in bold above the [message].
  final String? title;

  /// What the notice tells; decides its colours and its icon.
  final AppNoticeType type;

  /// Creates a notice; informative unless another [type] is given.
  const AppNotice({
    super.key,
    required this.message,
    this.title,
    this.type = AppNoticeType.info,
  });

  @override
  Widget build(BuildContext context) {
    final (
      Color background,
      Color foreground,
      Color iconColor,
      IconData icon,
    ) = switch (type) {
      AppNoticeType.info => (
        AppColors.infoTint,
        AppColors.ink,
        AppColors.info,
        Icons.info_outlined,
      ),
      AppNoticeType.success => (
        AppColors.positive,
        AppColors.onForest,
        AppColors.onForest,
        Icons.check_circle_outlined,
      ),
      AppNoticeType.error => (
        AppColors.danger,
        AppColors.onForest,
        AppColors.onForest,
        Icons.error_outlined,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: AppRadii.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: AppSizes.icon),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: AppTextStyles.bodyStrong.copyWith(
                        color: foreground,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                  ],
                  Text(
                    message,
                    style: AppTextStyles.body.copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
