import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/validators.dart';
import '../../view_models/legal_text_viewmodel.dart';
import '../../view_models/register_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_error_state.dart';
import '../common/app_notice.dart';
import '../common/app_skeleton.dart';
import '../common/app_text_field.dart';
import 'consent_checkbox.dart';
import 'password_requirements.dart';
import 'terms_sheet.dart';

/// The sign-up form: who the person is first, their access after, and the
/// two acceptances before the button.
///
/// It paints the state of the [RegisterViewModel] and tells it what the user
/// does; it sends nothing itself. When something has to be fixed, it takes
/// the cursor to the first input that needs it.
class RegisterForm extends StatefulWidget {
  /// State of the sign-up.
  final RegisterViewModel viewModel;

  /// Takes the person to the sign-in.
  final VoidCallback onGoToLogin;

  /// Creates the form over [viewModel].
  const RegisterForm({
    super.key,
    required this.viewModel,
    required this.onGoToLogin,
  });

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  /// Narrowest form in which first and last names fit side by side.
  static const double _nameRowMinWidth = 400;

  final _formKey = GlobalKey<FormState>();

  /// One per input, to move the cursor on with Enter and to take it to the
  /// input that has to be fixed.
  final Map<RegisterField, FocusNode> _focusNodes = {
    for (final field in RegisterField.values) field: FocusNode(),
  };

  RegisterViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_viewModel.canSubmit) return;

    final isFormValid = _formKey.currentState!.validate();
    await _viewModel.performRegister();
    if (!mounted) return;

    // An input that is far up the form would be fixed blind: the cursor
    // goes to the first one that failed, and the page scrolls to it.
    final fieldToFix = isFormValid
        ? _viewModel.firstRejectedField
        : _viewModel.firstInvalidField;
    _focusNodes[fieldToFix]?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final errorMessage = _viewModel.errorMessage;

        return Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Crea tu cuenta', style: AppTextStyles.h1),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'La necesitas para reservar y pagar tu experiencia.',
                  style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
                ),
                const SizedBox(height: AppSpacing.xl),
                const Text('Tus datos', style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.md),
                _buildNames(),
                const SizedBox(height: AppSpacing.md),
                _buildField(
                  RegisterField.cedula,
                  label: 'Cédula de ciudadanía',
                  icon: Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(
                      Validators.cedulaMaxLength,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _buildField(
                  RegisterField.phone,
                  label: 'Celular (opcional)',
                  hint: '3001234567',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(Validators.phoneLength),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                const Text('Tu acceso', style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.md),
                _buildField(
                  RegisterField.email,
                  label: 'Correo electrónico',
                  hint: 'nombre@correo.com',
                  helper: 'Ahí te enviaremos el enlace para activar tu cuenta.',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                const SizedBox(height: AppSpacing.md),
                _buildField(
                  RegisterField.password,
                  label: 'Contraseña',
                  icon: Icons.lock_outlined,
                  isPassword: true,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                const SizedBox(height: AppSpacing.xs),
                PasswordRequirements(
                  controller: _viewModel.controllerOf(RegisterField.password),
                ),
                const SizedBox(height: AppSpacing.md),
                _buildField(
                  RegisterField.confirmPassword,
                  label: 'Confirmar contraseña',
                  icon: Icons.lock_outlined,
                  isPassword: true,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                const SizedBox(height: AppSpacing.xl),
                if (_viewModel.textsStatus == LegalTextsStatus.failed)
                  AppErrorState(
                    key: const Key('register_terms_error'),
                    message:
                        'No pudimos cargar los textos que debes aceptar para '
                        'crear tu cuenta. Sin ellos no puedes crearla.',
                    onRetry: _viewModel.loadTexts,
                  ),
                _buildAcceptance(
                  key: const Key('register_terms'),
                  value: _viewModel.termsAccepted,
                  onChanged: _viewModel.setTermsAccepted,
                  label: 'Acepto los',
                  linkLabel: 'términos y condiciones',
                  sheetTitle: LegalText.terms.title,
                  text: _viewModel.termsText,
                  errorText: _viewModel.termsError,
                ),
                _buildAcceptance(
                  key: const Key('register_data_consent'),
                  value: _viewModel.dataConsent,
                  onChanged: _viewModel.setDataConsent,
                  label:
                      'Acepto la política de privacidad y el tratamiento de '
                      'mis datos personales.',
                  linkLabel: 'Leer la política',
                  sheetTitle: LegalText.privacyPolicy.title,
                  text: _viewModel.policyText,
                  errorText: _viewModel.dataConsentError,
                ),
                const SizedBox(height: AppSpacing.md),
                if (errorMessage != null) ...[
                  Semantics(
                    liveRegion: true,
                    child: AppNotice(
                      key: const Key('register_error'),
                      message: errorMessage,
                      type: AppNoticeType.error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppButton.primary(
                  key: const Key('register_submit'),
                  label: 'Crear mi cuenta',
                  isLoading: _viewModel.isLoading,
                  // Without the two texts there is nothing to accept: the
                  // button waits for them, and their place says why.
                  onPressed: _viewModel.textsStatus == LegalTextsStatus.ready
                      ? _submit
                      : null,
                  expand: true,
                ),
                const SizedBox(height: AppSpacing.xs),
                Center(
                  child: AppButton.text(
                    label: '¿Ya tienes cuenta? Inicia sesión',
                    onPressed: widget.onGoToLogin,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// First and last names: side by side when the form is wide enough for
  /// both, one below the other on a phone.
  Widget _buildNames() {
    final firstName = _buildField(
      RegisterField.firstName,
      label: 'Nombres',
      icon: Icons.person_outlined,
      keyboardType: TextInputType.name,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.givenName],
      inputFormatters: [
        LengthLimitingTextInputFormatter(Validators.nameMaxLength),
      ],
    );
    final lastName = _buildField(
      RegisterField.lastName,
      label: 'Apellidos',
      icon: Icons.person_outlined,
      keyboardType: TextInputType.name,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.familyName],
      inputFormatters: [
        LengthLimitingTextInputFormatter(Validators.nameMaxLength),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _nameRowMinWidth) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              firstName,
              const SizedBox(height: AppSpacing.md),
              lastName,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: firstName),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: lastName),
          ],
        );
      },
    );
  }

  /// One input of the form. Its value, its rule and what the API said about
  /// it come from the ViewModel; Enter moves on to the next input and, on the
  /// last one, sends the form.
  Widget _buildField(
    RegisterField field, {
    required String label,
    required IconData icon,
    String? hint,
    String? helper,
    bool isPassword = false,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Iterable<String> autofillHints = const <String>[],
    List<TextInputFormatter>? inputFormatters,
  }) {
    final isLast = field == RegisterField.values.last;

    return AppTextField(
      key: Key('register_${field.name}'),
      label: label,
      hint: hint,
      helper: helper,
      icon: icon,
      isPassword: isPassword,
      controller: _viewModel.controllerOf(field),
      focusNode: _focusNodes[field],
      validator: (_) => _viewModel.validate(field),
      errorText: _viewModel.rejectionOf(field),
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
      onChanged: (_) => _viewModel.onFieldEdited(field),
      onSubmitted: (_) => isLast
          ? _submit()
          : _focusNodes[RegisterField.values[field.index + 1]]!.requestFocus(),
    );
  }

  /// The acceptance of one of the two texts, with the link that opens it.
  ///
  /// While either text is on its way a placeholder holds the place of the
  /// checkbox; if one could not be loaded there is nothing to accept, and
  /// nothing is painted here.
  Widget _buildAcceptance({
    required Key key,
    required bool value,
    required ValueChanged<bool> onChanged,
    required String label,
    required String linkLabel,
    required String sheetTitle,
    required String? text,
    required String? errorText,
  }) {
    return switch (_viewModel.textsStatus) {
      LegalTextsStatus.loading => const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.xs),
        child: AppSkeleton(height: AppSizes.touchTarget),
      ),
      LegalTextsStatus.failed => const SizedBox.shrink(),
      LegalTextsStatus.ready => ConsentCheckbox(
        key: key,
        value: value,
        onChanged: onChanged,
        label: label,
        linkLabel: linkLabel,
        onLinkTap: () =>
            TermsSheet.show(context, title: sheetTitle, text: text ?? ''),
        errorText: errorText,
      ),
    };
  }
}
