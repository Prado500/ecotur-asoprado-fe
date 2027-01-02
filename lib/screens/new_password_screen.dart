import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/validators.dart';
import '../view_models/password_reset_viewmodel.dart';
import '../widgets/auth/email_link_form.dart';
import '../widgets/auth/password_requirements.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_text_field.dart';

/// Where the link that recovers a password lands, with or without a session
/// (ADR-0014): one column, as wide as a form, that asks for the new password
/// twice. The bar carries the logo alone.
///
/// The page asks for one thing at a time, under a title that stays. Once the
/// API changes the password it shows what the API answered and the way to
/// the sign-in. When the API rejects the link, the form that asks for
/// another one takes the place of the passwords. Without an answer the
/// reason goes over the button, which tries again with what was typed.
///
/// It only paints: [PasswordResetViewModel] holds the token and sends it.
class NewPasswordScreen extends StatefulWidget {
  /// Creates the page for [token]; a test may pass its own services.
  const NewPasswordScreen({
    super.key,
    required this.token,
    this.authService,
    this.sessionService,
  });

  /// Token that came in the link of the e-mail.
  final String token;

  /// Sends the new password and asks for another link; a test may pass its
  /// own.
  final AuthService? authService;

  /// The session to close once the password changes; a test may pass its
  /// own.
  final SessionService? sessionService;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  /// Marks where the page starts, its top margin included, to bring it back
  /// into view.
  final GlobalKey _topKey = GlobalKey();

  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmationFocus = FocusNode();

  late final PasswordResetViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PasswordResetViewModel(
      widget.authService ?? AuthService(),
      widget.sessionService ?? SessionService.shared,
      token: widget.token,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    _passwordFocus.dispose();
    _confirmationFocus.dispose();
    super.dispose();
  }

  /// Checks the two passwords, which paints what is wrong under each one,
  /// and takes the cursor to the first that has to be fixed.
  bool _checkPasswords() {
    if (_formKey.currentState!.validate()) return true;
    final isPasswordWrong =
        _viewModel.validatePassword(_passwordController.text) != null;
    (isPasswordWrong ? _passwordFocus : _confirmationFocus).requestFocus();
    return false;
  }

  /// Sends the new password. When the API changes it or rejects the link the
  /// form goes away, and whoever had scrolled down to the button would be
  /// left looking at something else: the page goes back to its start, where
  /// the answer is.
  Future<void> _changePassword() async {
    // Enter in the field also lands here, and it does not know that the
    // button is disabled while the request runs.
    if (_viewModel.isChanging || !_checkPasswords()) return;
    await _viewModel.changePassword(
      password: _passwordController.text,
      confirmation: _confirmationController.text,
    );
    if (!mounted) return;

    if (_viewModel.isChanged || _viewModel.isLinkRejected) {
      final top = _topKey.currentContext;
      if (top != null && top.mounted) Scrollable.ensureVisible(top);
    } else {
      // The API may have rejected the password: checking again says why
      // under its field.
      _checkPasswords();
    }
  }

  /// Leaves with go(), which replaces the stack and the address: the token
  /// of the link does not stay in the address bar. The sign-in opens over
  /// the cover.
  void _goToLogin() {
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      sessionService: widget.sessionService,
      showsNavigation: false,
      slivers: [
        SliverToBoxAdapter(
          child: AppContent.form(
            child: Padding(
              key: _topKey,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) => _buildContent(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The title, which stays, and under it what the moment asks for: the new
  /// password, the form that asks for another link, or what the API answered
  /// once it changed the password.
  Widget _buildContent() {
    final changedMessage = _viewModel.changedMessage;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Icon(
            Icons.lock_reset_outlined,
            size: AppSizes.iconLarge,
            color: AppColors.info,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: const Text('Restablecer contraseña', style: AppTextStyles.h1),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (changedMessage != null)
          ..._buildChanged(changedMessage)
        else if (_viewModel.isLinkRejected)
          ..._buildRejected()
        else
          _buildForm(),
      ],
    );
  }

  /// What the API answered when it changed the password, as it wrote it, and
  /// the way to the sign-in.
  List<Widget> _buildChanged(String message) {
    return [
      const SizedBox(height: AppSpacing.md),
      Semantics(
        liveRegion: true,
        child: AppNotice(
          key: const Key('reset_message'),
          message: message,
          type: AppNoticeType.success,
        ),
      ),
      const SizedBox(height: AppSpacing.xl),
      AppButton.primary(
        key: const Key('reset_login'),
        label: 'Iniciar sesión',
        expand: true,
        onPressed: _goToLogin,
      ),
    ];
  }

  /// Why the API rejected the link and the form that asks for another one,
  /// alone: that link is worth nothing now.
  List<Widget> _buildRejected() {
    return [
      const SizedBox(height: AppSpacing.md),
      ..._buildError(),
      const SizedBox(height: AppSpacing.md),
      EmailLinkForm(
        name: 'recovery',
        title: 'Pide otro enlace',
        help: 'Escribe el correo de tu cuenta.',
        submitLabel: 'Enviar enlace',
        isMainAction: true,
        isLoading: _viewModel.isRequesting,
        message: _viewModel.requestMessage,
        error: _viewModel.requestError,
        onSubmit: _viewModel.requestLink,
      ),
    ];
  }

  /// Why the last attempt did not work, or nothing. What is wrong with the
  /// password goes under its field instead.
  List<Widget> _buildError() {
    final changeError = _viewModel.changeError;

    return [
      if (changeError != null) ...[
        Semantics(
          liveRegion: true,
          child: AppNotice(
            key: const Key('reset_error'),
            message: changeError,
            type: AppNoticeType.error,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    ];
  }

  /// The new password, its rules, its second typing and the button.
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Con ella volverás a iniciar sesión. Al cambiarla se cierran '
              'las sesiones abiertas de tu cuenta.',
              style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              key: const Key('reset_password'),
              label: 'Contraseña nueva',
              icon: Icons.lock_outlined,
              isPassword: true,
              controller: _passwordController,
              focusNode: _passwordFocus,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              validator: _viewModel.validatePassword,
              onSubmitted: (_) => _confirmationFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.xs),
            PasswordRequirements(controller: _passwordController),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              key: const Key('reset_confirmation'),
              label: 'Confirmar contraseña',
              icon: Icons.lock_outlined,
              isPassword: true,
              controller: _confirmationController,
              focusNode: _confirmationFocus,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              validator: (value) => Validators.passwordConfirmation(
                value,
                _passwordController.text,
              ),
              onSubmitted: (_) => _changePassword(),
            ),
            const SizedBox(height: AppSpacing.xl),
            ..._buildError(),
            AppButton.primary(
              key: const Key('reset_submit'),
              label: 'Cambiar mi contraseña',
              expand: true,
              isLoading: _viewModel.isChanging,
              onPressed: _changePassword,
            ),
          ],
        ),
      ),
    );
  }
}
