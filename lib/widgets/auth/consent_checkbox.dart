import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// A checkbox with the sentence the person accepts by marking it.
///
/// The box measures 48 px to the touch on every platform because the theme
/// says so (`checkboxTheme` in `main.dart`), and a tap on the sentence marks
/// it too. Part of the sentence can be a link ([linkLabel]) that opens what
/// is being accepted; the link is a control of its own, so opening it never
/// marks the box. What is missing is said under the sentence ([errorText]).
class ConsentCheckbox extends StatelessWidget {
  /// Whether the box is marked.
  final bool value;

  /// Called with the new state when the box or the sentence is tapped.
  final ValueChanged<bool> onChanged;

  /// The sentence, or its beginning when it ends with a link.
  final String label;

  /// Words at the end of the sentence that open what is being accepted.
  final String? linkLabel;

  /// What a tap on [linkLabel] does.
  final VoidCallback? onLinkTap;

  /// What to say under the sentence when the acceptance is missing.
  final String? errorText;

  /// Creates a checkbox with its sentence.
  const ConsentCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.linkLabel,
    this.onLinkTap,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final linkLabel = this.linkLabel;
    final errorText = this.errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The box says the whole sentence to a screen reader; the visible
            // text is left out so it is not read twice.
            Checkbox(
              value: value,
              isError: errorText != null,
              semanticLabel: linkLabel == null ? label : '$label $linkLabel',
              onChanged: (checked) => onChanged(checked ?? false),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.touchTarget,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1,
                  child: Wrap(
                    spacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ExcludeSemantics(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onChanged(!value),
                          child: Text(label, style: AppTextStyles.bodySmall),
                        ),
                      ),
                      if (linkLabel != null)
                        _InlineLink(label: linkLabel, onTap: onLinkTap),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSizes.touchTarget + AppSpacing.xs,
              bottom: AppSpacing.xs,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText,
                style: AppTextStyles.label.copyWith(color: AppColors.danger),
              ),
            ),
          ),
      ],
    );
  }
}

/// Words inside a sentence that open something: underlined, in the colour of
/// a link, 48 px high and reachable with the keyboard.
class _InlineLink extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _InlineLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: AppTextStyles.bodySmallStrong.copyWith(
                color: AppColors.info,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.info,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
