import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// The only text field of the client: a label above and the field below.
///
/// Fill, border, focus and error colours come from the theme; this widget
/// adds the label, the eye that shows or hides a password, and validation
/// while the user types.
class AppTextField extends StatefulWidget {
  /// Text above the field that says what goes in it.
  final String label;

  /// Holds what the user types.
  final TextEditingController controller;

  /// Example shown inside the field while it is empty.
  final String? hint;

  /// Optional icon at the start of the field.
  final IconData? icon;

  /// Whether the text is hidden and the field shows the eye to reveal it.
  final bool isPassword;

  /// Returns the message to show under the field, or null if the value is
  /// valid. It runs as the user types.
  final String? Function(String?)? validator;

  /// Lines the field shows; more than one for a long text.
  final int maxLines;

  /// Keyboard a phone opens for this field.
  final TextInputType? keyboardType;

  /// Rules that rewrite the text as it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Creates a field with its [label] above.
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.isPassword = false,
    this.validator,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _isObscured = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.isPassword && _isObscured,
          keyboardType: widget.keyboardType,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          validator: widget.validator,
          inputFormatters: widget.inputFormatters,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.icon == null
                ? null
                : Icon(widget.icon, size: AppSizes.icon),
            suffixIcon: widget.isPassword ? _buildEye() : null,
          ),
        ),
      ],
    );
  }

  /// The eye of a password field. Its icon and its tooltip name what a tap
  /// will do, not the current state.
  Widget _buildEye() {
    return IconButton(
      tooltip: _isObscured ? 'Mostrar contraseña' : 'Ocultar contraseña',
      icon: Icon(
        _isObscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: AppSizes.icon,
      ),
      onPressed: () => setState(() => _isObscured = !_isObscured),
    );
  }
}
