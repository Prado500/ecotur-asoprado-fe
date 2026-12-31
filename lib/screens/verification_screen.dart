import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../view_models/verification_viewmodel.dart';
import '../widgets/auth/resend_verification_form.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_shell.dart';

/// Where the link of the verification e-mail lands, inside the frame every
/// page shares: one column, as wide as a form, that asks the person to
/// confirm the address. The bar carries the logo alone.
///
/// The page asks for one thing at a time. Once the API accepts the token it
/// shows what the API answered and the way to the sign-in; it promises
/// nothing of its own. Without an answer, or when the server failed, the
/// reason goes over the button, which tries again. When the API rejects the
/// token, the form that asks for another link takes the place of the button.
///
/// It only paints: [VerificationViewModel] holds the token and sends it.
class VerificationScreen extends StatefulWidget {
  /// Token that came in the link of the e-mail.
  final String token;

  /// Sends the token and asks for another link; a test may pass its own.
  final AuthService? authService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  /// Creates the screen for [token]; a test may pass its own services.
  const VerificationScreen({
    super.key,
    required this.token,
    this.authService,
    this.sessionService,
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  /// Marks where the page starts, to bring it back into view.
  final GlobalKey _topKey = GlobalKey();

  late final VerificationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VerificationViewModel(
      widget.authService ?? AuthService(),
      token: widget.token,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Sends the token. When the API accepts or rejects it the button goes
  /// away, and whoever had scrolled down to it would be left looking at
  /// something else: the page goes back to its start, where the answer is.
  Future<void> _verify() async {
    await _viewModel.performVerification();
    if (!_viewModel.isVerified && !_viewModel.offersResend) return;
    final top = _topKey.currentContext;
    if (top != null && top.mounted) Scrollable.ensureVisible(top);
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

  /// The title, which stays, and under it what the moment asks for: the
  /// button that confirms, the form that asks for another link, or what the
  /// API answered once it accepted the token.
  Widget _buildContent() {
    final verifiedMessage = _viewModel.verifiedMessage;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          key: _topKey,
          alignment: Alignment.centerLeft,
          child: const Icon(
            Icons.mark_email_read_outlined,
            size: AppSizes.iconLarge,
            color: AppColors.info,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: const Text(
            'Verificación de tu correo',
            key: Key('verification_title'),
            style: AppTextStyles.h1,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (verifiedMessage != null)
          ..._buildVerified(verifiedMessage)
        else if (_viewModel.offersResend)
          ..._buildRejected()
        else
          ..._buildPending(),
      ],
    );
  }

  /// What the API answered when it accepted the token, as it wrote it, and
  /// the way to the sign-in.
  List<Widget> _buildVerified(String message) {
    return [
      const SizedBox(height: AppSpacing.md),
      Semantics(
        liveRegion: true,
        child: AppNotice(
          key: const Key('verification_message'),
          message: message,
          type: AppNoticeType.success,
        ),
      ),
      const SizedBox(height: AppSpacing.xl),
      AppButton.primary(
        key: const Key('verification_login'),
        label: 'Iniciar sesión',
        expand: true,
        onPressed: _goToLogin,
      ),
    ];
  }

  /// Why the API rejected the token and the form that asks for another link,
  /// alone: that link is worth nothing now, so it is not sent again.
  List<Widget> _buildRejected() {
    return [
      const SizedBox(height: AppSpacing.md),
      ..._buildError(),
      const SizedBox(height: AppSpacing.md),
      ResendVerificationForm(
        key: const Key('verification_resend'),
        viewModel: _viewModel,
        title: '¿Problemas con el enlace?',
        isMainAction: true,
      ),
    ];
  }

  /// Why the last attempt to send the token did not work, or nothing.
  List<Widget> _buildError() {
    final errorMessage = _viewModel.errorMessage;

    return [
      if (errorMessage != null) ...[
        Semantics(
          liveRegion: true,
          child: AppNotice(
            key: const Key('verification_error'),
            message: errorMessage,
            type: AppNoticeType.error,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    ];
  }

  /// The button that sends the token. After an attempt that got no answer,
  /// or one the server failed, the reason goes over it.
  List<Widget> _buildPending() {
    return [
      Text(
        'Toca el botón para confirmar el correo de tu cuenta en Ecotur '
        'ASOPRADO.',
        style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
      ),
      const SizedBox(height: AppSpacing.xl),
      ..._buildError(),
      AppButton.primary(
        key: const Key('verification_submit'),
        label: 'Verificar mi cuenta',
        expand: true,
        isLoading: _viewModel.isLoading,
        onPressed: _verify,
      ),
    ];
  }
}
