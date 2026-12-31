import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/validators.dart';
import '../../view_models/verification_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_notice.dart';
import '../common/app_text_field.dart';

/// Asks for another verification e-mail: one field for the address, one
/// button and, under them, what the API answered.
///
/// The page the link of the e-mail opens shows it when the API rejected the
/// link, as the one thing left to do there; the sign-in shows it to whoever
/// asks for it, under its own main button. It paints the state of the
/// [VerificationViewModel] and sends nothing itself.
///
/// What the API answers is painted as something to know, not as a success:
/// it answers the same whether an e-mail went out or not.
class ResendVerificationForm extends StatefulWidget {
  /// Creates the form over [viewModel]. With an [initialEmail], the field
  /// starts with it, so the person does not type it again.
  const ResendVerificationForm({
    super.key,
    required this.viewModel,
    this.initialEmail = '',
    this.title = 'Pide otro enlace de verificación',
    this.isMainAction = false,
  });

  /// State of the request for another link.
  final VerificationViewModel viewModel;

  /// Address the field starts with.
  final String initialEmail;

  /// What the form is headed with.
  final String title;

  /// Whether asking for the link is the main action of the page. Where the
  /// page already has one, the button is a secondary one.
  final bool isMainAction;

  @override
  State<ResendVerificationForm> createState() => _ResendVerificationFormState();
}

class _ResendVerificationFormState extends State<ResendVerificationForm> {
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
    if (widget.viewModel.isResending) return;
    if (!_formKey.currentState!.validate()) return;
    widget.viewModel.resendVerification(_emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final message = widget.viewModel.resendMessage;
        final error = widget.viewModel.resendError;

        return Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(widget.title, style: AppTextStyles.h3),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Escribe el correo con el que creaste tu cuenta.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                key: const Key('resend_email'),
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
                    key: const Key('resend_message'),
                    message: message,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (error != null) ...[
                Semantics(
                  liveRegion: true,
                  child: AppNotice(
                    key: const Key('resend_error'),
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
      },
    );
  }

  /// The button that asks for the link, as prominent as the page needs it.
  Widget _buildSubmit() {
    const key = Key('resend_submit');
    const label = 'Pedir otro enlace';
    final isLoading = widget.viewModel.isResending;

    return widget.isMainAction
        ? AppButton.primary(
            key: key,
            label: label,
            isLoading: isLoading,
            onPressed: _submit,
            expand: true,
          )
        : AppButton.secondary(
            key: key,
            label: label,
            isLoading: isLoading,
            onPressed: _submit,
            expand: true,
          );
  }
}
