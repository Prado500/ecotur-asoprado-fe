import 'package:flutter/material.dart';
import '../../view_models/verification_viewmodel.dart';
import 'email_link_form.dart';

/// Asks for another verification e-mail, with the form every link that
/// arrives by e-mail is asked for with.
///
/// The page the link of the e-mail opens shows it when the API rejected the
/// link, as the one thing left to do there; the sign-in shows it to whoever
/// asks for it, under its own main button. It paints the state of the
/// [VerificationViewModel] and sends nothing itself.
class ResendVerificationForm extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => EmailLinkForm(
        name: 'resend',
        title: title,
        help: 'Escribe el correo con el que creaste tu cuenta.',
        submitLabel: 'Pedir otro enlace',
        initialEmail: initialEmail,
        isMainAction: isMainAction,
        isLoading: viewModel.isResending,
        message: viewModel.resendMessage,
        error: viewModel.resendError,
        onSubmit: viewModel.resendVerification,
      ),
    );
  }
}
