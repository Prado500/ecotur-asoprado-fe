import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../view_models/password_reset_viewmodel.dart';
import '../widgets/auth/email_link_form.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_shell.dart';

/// Where whoever forgot their password asks for the link that sets a new one
/// (ADR-0014).
///
/// It shows what the API answers, which is the same whether the address has
/// an account or not, and keeps the form, so another link can be asked for.
/// It only paints: [PasswordResetViewModel] sends the request.
class PasswordScreen extends StatefulWidget {
  /// Creates the page; a test may pass its own services.
  const PasswordScreen({
    super.key,
    this.initialEmail = '',
    this.authService,
    this.sessionService,
  });

  /// Address the field starts with: the one typed at the sign-in, if any.
  final String initialEmail;

  /// Asks for the link; a test may pass its own.
  final AuthService? authService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  late final PasswordResetViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PasswordResetViewModel(
      widget.authService ?? AuthService(),
      widget.sessionService ?? SessionService.shared,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      sessionService: widget.sessionService,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppContent(
                child: Padding(
                  padding: EdgeInsets.only(top: AppSpacing.xs),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AppBackButton(),
                  ),
                ),
              ),
              AppContent.form(
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.xxs,
                    bottom: AppSpacing.section,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        header: true,
                        child: const Text(
                          'Recuperar contraseña',
                          style: AppTextStyles.h1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Escribe el correo de tu cuenta. Ahí te llegará un '
                        'enlace para crear una contraseña nueva.',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ListenableBuilder(
                        listenable: _viewModel,
                        builder: (context, _) => EmailLinkForm(
                          name: 'recovery',
                          submitLabel: 'Enviar enlace',
                          initialEmail: widget.initialEmail,
                          isMainAction: true,
                          isLoading: _viewModel.isRequesting,
                          message: _viewModel.requestMessage,
                          error: _viewModel.requestError,
                          onSubmit: _viewModel.requestLink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
