import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// One choice of an [AppPillSelector]: the value it stands for and the words
/// the person reads.
class AppPillOption<T> {
  /// Describes a choice.
  const AppPillOption({required this.value, required this.label});

  /// What the selector hands back when this choice is taken.
  final T value;

  /// The words on the pill.
  final String label;
}

/// A row of pills of which exactly one is chosen, to filter a list.
///
/// The pills wrap to another line when they do not fit, so the row never
/// overflows. The chosen pill is filled and carries a check mark, so the
/// colour is not the only signal.
class AppPillSelector<T> extends StatelessWidget {
  /// Creates a selector with [options] and marks the one equal to
  /// [selected].
  const AppPillSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  /// The choices, in the order they are painted.
  final List<AppPillOption<T>> options;

  /// The value of the chosen option.
  final T selected;

  /// Called with the value of the pill the person taps.
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final option in options)
          _Pill(
            label: option.label,
            isSelected: option.value == selected,
            onTap: () => onSelected(option.value),
          ),
      ],
    );
  }
}

/// One pill, at least 48 px tall.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppColors.onForest : AppColors.ink;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.info : AppColors.surface,
        shape: StadiumBorder(
          side: BorderSide(color: isSelected ? AppColors.info : AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected) ...[
                    Icon(
                      Icons.check_outlined,
                      size: AppSizes.iconSmall,
                      color: foreground,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmallStrong.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
