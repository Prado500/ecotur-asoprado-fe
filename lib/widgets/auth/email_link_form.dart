import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/validators.dart';
import '../common/app_button.dart';
import '../common/app_notice.dart';
import '../common/app_text_field.dart';

/// Asks for a link that arrives by e-mail: one field for the address, one
/// button and, between them, what the API answered.
///
/// It serves the link that verifies an address and the one that recovers a
/// password. It knows neither: whoever uses it says what it reads and what
/// the button does.
///
/// What the API answers is painted as something to know, not as a success:
/// it answers the same whether an e-mail went out or not. The form stays, so
/// another link can be asked for.
class EmailLinkForm extends StatefulWidget {
  /// Creates the form. Its controls are keyed after [name]. With an
  /// [initialEmail], the field starts with it, so the person does not type
  /// it again.
  const EmailLinkForm({
    super.key,
    required this.name,
    required this.submitLabel,
    required this.onSubmit,
    this.title,
    this.help,
    this.initialEmail = '',
    this.isLoading = false,
    this.message,
    this.error,
    this.isMainAction = false,
  });

  /// What the keys of the field, the button and the answers start with.
  final String name;

  /// Text of the button.
  final String submitLabel;

  /// Asks for the link with the address typed, once it is a valid one.
  final ValueChanged<String> onSubmit;

  /// What the form is headed with. A page whose own title already says it
  /// leaves it out.
  final String? title;

  /// Which address to type, under the [title].
  final String? help;

  /// Address the field starts with.
  final String initialEmail;

  /// Whether the link is being asked for.
  final bool isLoading;

  /// What the API answered to the last request, or `null`.
  final String? message;

  /// Why the last request did not work, or `null`.
  final String? error;

  /// Whether asking for the link is the main action of the page. Where the
  /// page already has one, the button is a secondary one.
  final bool isMainAction;

  @override
  State<EmailLinkForm> createState() => _EmailLinkFormState();
}

class _EmailLinkFormState extends State<EmailLinkForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    // Enter in the field also lands here, and it does not know that the
    // button is disabled while the request runs.
    if (widget.isLoading) return;
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(_emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final help = widget.help;
    final message = widget.message;
    final error = widget.error;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Semantics(
              header: true,
              child: Text(title, style: AppTextStyles.h3),
            ),
            const SizedBox(height: AppSpacing.xxs),
          ],
          if (help != null) ...[
            Text(
              help,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppTextField(
            key: Key('${widget.name}_email'),
            label: 'Correo electrónico',
            hint: 'nombre@correo.com',
            icon: Icons.email_outlined,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.md),
          if (message != null) ...[
            Semantics(
              liveRegion: true,
              child: AppNotice(
                key: Key('${widget.name}_message'),
                message: message,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (error != null) ...[
            Semantics(
              liveRegion: true,
              child: AppNotice(
                key: Key('${widget.name}_error'),
                message: error,
                type: AppNoticeType.error,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _buildSubmit(),
        ],
      ),
    );
  }

  /// The button that asks for the link, as prominent as the page needs it.
  Widget _buildSubmit() {
    final key = Key('${widget.name}_submit');

    return widget.isMainAction
        ? AppButton.primary(
            key: key,
            label: widget.submitLabel,
            isLoading: widget.isLoading,
            onPressed: _submit,
            expand: true,
          )
        : AppButton.secondary(
            key: key,
            label: widget.submitLabel,
            isLoading: widget.isLoading,
            onPressed: _submit,
            expand: true,
          );
  }
}
