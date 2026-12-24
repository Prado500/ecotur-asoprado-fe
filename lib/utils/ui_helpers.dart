import 'package:flutter/material.dart';
import '../theme/app_dimens.dart';
import '../widgets/common/app_notice.dart';

/// Feedback that any screen can show without drawing it again.
class UIHelpers {
  /// Shows [message] in a floating notice at the bottom of the screen: an
  /// error by default, a success when [isError] is false.
  ///
  /// The notice is an [AppNotice], so it looks the same as the ones painted
  /// inside a page; on a wide window it keeps the width of a form instead of
  /// stretching from side to side.
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = true,
  }) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        padding: EdgeInsets.zero,
        content: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
            child: AppNotice(
              message: message,
              type: isError ? AppNoticeType.error : AppNoticeType.success,
            ),
          ),
        ),
      ),
    );
  }
}
