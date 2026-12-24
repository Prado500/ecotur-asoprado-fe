import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// One choice of an [AppDropdown]: the value the code works with and the
/// words the user reads for it.
class AppDropdownItem<T> {
  /// What the screen receives when the user picks this choice.
  final T value;

  /// The words shown for the choice.
  final String label;

  /// Describes a choice of a selector.
  const AppDropdownItem({required this.value, required this.label});
}

/// The only selector of the client: a label above and the list of choices
/// below, with the same look as [AppTextField].
///
/// Fill, border and focus colours come from the theme. The selector keeps the
/// chosen value itself: [initialValue] only says where it starts, and every
/// change is reported through [onChanged].
class AppDropdown<T> extends StatelessWidget {
  /// Text above the selector that says what is being chosen.
  final String label;

  /// The choices, in the order they are listed.
  final List<AppDropdownItem<T>> items;

  /// The choice shown at first. It has to be the value of one of the [items].
  final T? initialValue;

  /// Called with the new value each time the user picks a choice. With null
  /// the selector is disabled.
  final ValueChanged<T?>? onChanged;

  /// Creates a selector with its [label] above.
  const AppDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<T>(
          initialValue: initialValue,
          isExpanded: true,
          // Without its own style a Material selector writes in the bold
          // titleMedium of the theme; a selector reads like a field.
          style: AppTextStyles.body,
          icon: const Icon(Icons.expand_more_outlined),
          iconEnabledColor: AppColors.inkMuted,
          iconDisabledColor: AppColors.disabledText,
          dropdownColor: AppColors.surface,
          borderRadius: AppRadii.field,
          onChanged: onChanged,
          items: [
            for (final item in items)
              DropdownMenuItem<T>(value: item.value, child: Text(item.label)),
          ],
        ),
      ],
    );
  }
}
