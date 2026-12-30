import 'package:flutter/material.dart';
import '../services/session_service.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_shell.dart';

/// Tells the user that recovering a password is not available yet and offers
/// the way back to the sign-in.
///
/// It promises no date and invents no contact: the client only knows that the
/// option does not exist yet. The arrow at the top and the button do the
/// same. It sits inside the frame every page shares.
class PasswordScreen extends StatelessWidget {
  /// Creates the password recovery screen; a test may pass its own
  /// [sessionService].
  const PasswordScreen({super.key, this.sessionService});

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  @override
  Widget build(BuildContext context) {
    return AppShell(
      sessionService: sessionService,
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
                      const SizedBox(height: AppSpacing.lg),
                      const AppNotice(
                        title: 'Todavía no puedes recuperar tu contraseña aquí',
                        message:
                            'Esta opción aún no está disponible. Si recuerdas tu '
                            'contraseña, vuelve e inicia sesión.',
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppButton.primary(
                        label: 'Volver al inicio de sesión',
                        onPressed: () => Navigator.pop(context),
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
