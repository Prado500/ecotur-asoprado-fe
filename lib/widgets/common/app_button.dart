import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import 'hover_zoom_wrapper.dart';

/// The three looks a button can have.
enum _AppButtonVariant { primary, secondary, text }

/// The only button of the client. A screen never uses a Material button
/// directly: it picks one of the three constructors.
///
/// Colours, shape and height come from the theme; this widget adds what
/// Material does not give: the loading state, the hover effect and the option
/// of filling the available width.
class AppButton extends StatelessWidget {
  /// Text of the button.
  final String label;

  /// What the button does. With null the button is disabled.
  final VoidCallback? onPressed;

  /// Optional icon painted before the [label].
  final IconData? icon;

  /// Whether the request this button fired is still running. While it is,
  /// the button is disabled and shows a spinner, so it cannot be sent twice.
  final bool isLoading;

  /// Whether the action destroys something. Only the secondary button has it.
  final bool isDanger;

  /// Whether the button fills the width it is given.
  final bool expand;

  final _AppButtonVariant _variant;

  /// The main action: orange, and only one per screen or per dialog.
  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  }) : isDanger = false,
       _variant = _AppButtonVariant.primary;

  /// Any other action, and every action inside a list. With [isDanger] it
  /// warns that the action destroys something.
  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDanger = false,
    this.expand = false,
  }) : _variant = _AppButtonVariant.secondary;

  /// An action with the weight of a link.
  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  }) : isDanger = false,
       _variant = _AppButtonVariant.text;

  static const double _spinnerStroke = 2;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;
    final effectiveOnPressed = isEnabled ? onPressed : null;
    final content = _buildContent();

    final Widget button = switch (_variant) {
      _AppButtonVariant.primary => FilledButton(
        onPressed: effectiveOnPressed,
        child: content,
      ),
      _AppButtonVariant.secondary => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: isDanger && isEnabled
            ? OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              )
            : null,
        child: content,
      ),
      _AppButtonVariant.text => TextButton(
        onPressed: effectiveOnPressed,
        child: content,
      ),
    };

    final hoverable = HoverZoomWrapper(enabled: isEnabled, child: button);

    return expand
        ? SizedBox(width: double.infinity, child: hoverable)
        : hoverable;
  }

  /// The label, preceded by the spinner while loading or by the icon if the
  /// button has one. The label stays visible while loading so the button
  /// keeps its width and still says what is being done.
  Widget _buildContent() {
    final Widget? leading = isLoading
        ? const SizedBox.square(
            dimension: AppSizes.iconSmall,
            child: CircularProgressIndicator(
              strokeWidth: _spinnerStroke,
              color: AppColors.disabledText,
              semanticsLabel: 'Cargando',
            ),
          )
        : icon != null
        ? Icon(icon, size: AppSizes.icon)
        : null;

    final text = Text(label, textAlign: TextAlign.center);
    if (leading == null) return text;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        leading,
        const SizedBox(width: AppSpacing.xs),
        Flexible(child: text),
      ],
    );
  }
}
