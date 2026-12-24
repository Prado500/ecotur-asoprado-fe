import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// The only text field of the client: a label above and the field below.
///
/// Fill, border, focus and error colours come from the theme; this widget
/// adds the label, the eye that shows or hides a password, and the moment a
/// value is checked.
///
/// A field does not complain while it is being filled in for the first time.
/// Its [validator] runs when the user leaves the field with something typed
/// and when the form is sent; once the field shows a message, it runs on
/// every change, so the message goes away as soon as the value is right.
class AppTextField extends StatefulWidget {
  /// Text above the field that says what goes in it.
  final String label;

  /// Holds what the user types.
  final TextEditingController controller;

  /// Example shown inside the field while it is empty.
  final String? hint;

  /// Line under the field that says what the value is for.
  final String? helper;

  /// Optional icon at the start of the field.
  final IconData? icon;

  /// Whether the text is hidden and the field shows the eye to reveal it.
  final bool isPassword;

  /// Returns the message to show under the field, or null if the value is
  /// valid.
  final String? Function(String?)? validator;

  /// A message that comes from outside the field, such as a rejection of the
  /// API. While it is not null it is shown instead of what [validator] says.
  final String? errorText;

  /// Lines the field shows; more than one for a long text.
  final int maxLines;

  /// Keyboard a phone opens for this field.
  final TextInputType? keyboardType;

  /// Rules that rewrite the text as it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Which letters a phone keyboard writes in capitals on its own.
  final TextCapitalization textCapitalization;

  /// What the value is, so the browser or the phone can offer to fill it in
  /// (see [AutofillHints]). With none, the browser still offers what was
  /// typed before in the same field.
  final Iterable<String> autofillHints;

  /// What the Enter key of the keyboard does: go on to the next field or
  /// finish.
  final TextInputAction? textInputAction;

  /// Lets the screen move the cursor to this field.
  final FocusNode? focusNode;

  /// Called with the new text each time the user changes it.
  final ValueChanged<String>? onChanged;

  /// Called when the user presses Enter in the field.
  final ValueChanged<String>? onSubmitted;

  /// Creates a field with its [label] above.
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.icon,
    this.isPassword = false,
    this.validator,
    this.errorText,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints = const <String>[],
    this.textInputAction,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _fieldKey = GlobalKey<FormFieldState<String>>();
  FocusNode? _ownFocusNode;
  bool _isObscured = true;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_validateOnLeave);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_validateOnLeave);
      _focusNode.addListener(_validateOnLeave);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_validateOnLeave);
    _ownFocusNode?.dispose();
    super.dispose();
  }

  /// Checks the value when the user leaves the field. An empty field is left
  /// alone: passing through it is not a mistake until the form is sent.
  void _validateOnLeave() {
    if (_focusNode.hasFocus || widget.controller.text.isEmpty) return;
    _fieldKey.currentState?.validate();
  }

  /// While the field shows a message, checks the value again on every change.
  void _handleChanged(String value) {
    widget.onChanged?.call(value);
    final field = _fieldKey.currentState;
    if (field != null && field.hasError) field.validate();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          key: _fieldKey,
          controller: widget.controller,
          focusNode: _focusNode,
          obscureText: widget.isPassword && _isObscured,
          keyboardType: widget.keyboardType,
          textCapitalization: widget.textCapitalization,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          validator: widget.validator,
          forceErrorText: widget.errorText,
          inputFormatters: widget.inputFormatters,
          onChanged: _handleChanged,
          onFieldSubmitted: widget.onSubmitted,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: widget.helper,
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
