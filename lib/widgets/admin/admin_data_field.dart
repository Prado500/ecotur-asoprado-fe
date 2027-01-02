import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// One value of a reservation as the administration reads it: what it is,
/// above, and the value below, so a long one has the whole width. A screen
/// reader says both at once.
///
/// The list of the administration and the page of a reservation share it.
class AdminDataField extends StatelessWidget {
  /// Creates a field that reads [caption] above [value].
  const AdminDataField({
    super.key,
    required this.caption,
    required this.value,
    this.detail,
  });

  /// What the value is.
  final String caption;

  /// The value.
  final String value;

  /// Something that goes with the value, under it and lighter, if there is.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            caption,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          Text(value, style: AppTextStyles.bodyStrong),
          if (detail != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              detail,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
