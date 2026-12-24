import 'package:flutter/material.dart';
import '../theme/app_dimens.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_notice.dart';

/// Tells the user that recovering a password is not available yet and offers
/// the way back to the sign-in.
///
/// It promises no date and invents no contact: the client only knows that the
/// option does not exist yet. The arrow of the bar and the button do the same.
class PasswordScreen extends StatelessWidget {
  /// Creates the password recovery screen.
  const PasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Recuperar contraseña'),
      ),
      // The notice and its button are the whole page, so they sit in the
      // middle of it instead of leaving the rest of the page empty below.
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: AppContent.form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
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
        ),
      ),
    );
  }
}
