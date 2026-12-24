import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import 'app_button.dart';

/// What a screen paints when its request failed: what happened and a button
/// to try again.
///
/// The button is secondary because the screen that fails may already have its
/// own main action.
class AppErrorState extends StatelessWidget {
  /// What went wrong, as the ViewModel reports it.
  final String message;

  /// Repeats the request that failed.
  final VoidCallback onRetry;

  /// Creates the error state of a screen or of a list.
  const AppErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton.secondary(
              label: 'Reintentar',
              icon: Icons.refresh_outlined,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
