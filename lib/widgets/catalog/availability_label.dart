import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// Says whether a package can be booked: a dot and "Disponible" or
/// "Próximamente".
///
/// It repeats what `is_available` says and nothing else: the API states no
/// day, so the label names none.
class AvailabilityLabel extends StatelessWidget {
  /// Whether the API marks the package as available.
  final bool isAvailable;

  /// Creates the label for a package that is, or is not, available.
  const AvailabilityLabel({super.key, required this.isAvailable});

  static const double _dotSize = 8;

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppColors.positive : AppColors.inkMuted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: _dotSize,
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            isAvailable ? 'Disponible' : 'Próximamente',
            style: AppTextStyles.labelStrong.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
