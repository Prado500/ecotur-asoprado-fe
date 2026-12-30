import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../utils/ui_helpers.dart';
import '../view_models/admin_user_form_viewmodel.dart';
import '../widgets/admin/admin_section_card.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_dropdown.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/common/app_text_field.dart';

/// The form that creates a user account or edits an existing one.
///
/// Whoever manages users may edit an account. Only a superadmin creates one:
/// anyone else who opens the creation form reads who can do it and how a
/// tourist gets an account, instead of a form they could not send.
class AdminUserFormScreen extends StatefulWidget {
  /// Sends the account to the API; a test may pass its own.
  final UserService? userService;

  /// Tells the role of whoever is signed in; a test may pass its own.
  final SessionService? sessionService;

  /// The account to edit. With null the form creates a new one.
  final UserModel? userToEdit;

  /// Creates the user form; with [userToEdit] it edits that account.
  const AdminUserFormScreen({
    super.key,
    this.userService,
    this.sessionService,
    this.userToEdit,
  });

  @override
  State<AdminUserFormScreen> createState() => _AdminUserFormScreenState();
}

class _AdminUserFormScreenState extends State<AdminUserFormScreen> {
  /// The roles a new account can be given, as the API names them. Tourist is
  /// not one of them: the account of a tourist is born when its owner signs
  /// up.
  static const List<String> _creatableRoles = ['superadmin', 'admin'];

  /// Height of each block painted while the role is being read: about the
  /// height of a section of the form.
  static const double _sectionPlaceholderHeight = 240;

  final _formKey = GlobalKey<FormState>();
  late final AdminUserFormViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AdminUserFormViewModel(
      widget.userService ?? UserService(),
      widget.sessionService ?? SessionService.shared,
      userToEdit: widget.userToEdit,
    );
    _viewModel.addListener(_onViewModelChange);
    _viewModel.loadRole();
  }

  void _onViewModelChange() {
    if (_viewModel.errorMessage != null) {
      UIHelpers.showSnackBar(context, _viewModel.errorMessage!, isError: true);
      _viewModel.clearError();
    }

    if (_viewModel.isSuccess) {
      final msg = _viewModel.isEditMode
          ? 'Usuario actualizado exitosamente'
          : 'Cuenta de usuario creada con éxito';
      UIHelpers.showSnackBar(context, msg, isError: false);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChange);
    _viewModel.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;
    _viewModel.isEditMode ? _viewModel.updateUser() : _viewModel.saveUser();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final access = _viewModel.access;

        return Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            title: Text(
              _viewModel.isEditMode ? 'Editar perfil' : 'Nuevo usuario',
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: switch (access) {
              AdminUserFormAccess.checking => _buildChecking(),
              AdminUserFormAccess.denied => _buildSuperAdminOnly(context),
              AdminUserFormAccess.granted => _buildForm(context),
            },
          ),
          // Without a form there is nothing to send.
          bottomNavigationBar: access == AdminUserFormAccess.granted
              ? _buildSubmitBar(context)
              : null,
        );
      },
    );
  }

  /// Grey blocks in the place of the form while the role is being read.
  Widget _buildChecking() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: AppContent(
        child: AppSkeletonList(itemHeight: _sectionPlaceholderHeight, count: 2),
      ),
    );
  }

  /// What someone who is not a superadmin reads instead of the creation
  /// form, with the way back.
  Widget _buildSuperAdminOnly(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: AppContent.form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppNotice(
                key: Key('user_form_superadmin_only'),
                title: 'Solo un superadministrador puede crear cuentas',
                message:
                    'Un turista crea la suya desde el registro. Tú puedes '
                    'editar las cuentas que ya existen.',
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton.primary(
                key: const Key('user_form_back'),
                label: 'Volver',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The two sections of the form. The citizenship card, the password and
  /// the role are only asked for when the account is new.
  Widget _buildForm(BuildContext context) {
    final isEditMode = _viewModel.isEditMode;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: AppContent(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminSectionCard(
                title: 'Información personal',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isEditMode) ...[
                      AppTextField(
                        key: const Key('user_form_cedula'),
                        label: 'Cédula de ciudadanía',
                        hint: 'Ej. 1005911792',
                        controller: _viewModel.cedulaController,
                        keyboardType: TextInputType.number,
                        validator: _validateCedula,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    _buildNames(context),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Teléfono',
                      hint: '3120000000',
                      controller: _viewModel.phoneController,
                      keyboardType: TextInputType.number,
                      validator: _validatePhone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AdminSectionCard(
                title: 'Seguridad y acceso',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTextField(
                      label: 'Correo electrónico',
                      hint: 'usuario@ecotur.com',
                      controller: _viewModel.emailController,
                      validator: _validateEmail,
                    ),
                    if (!isEditMode) ...[
                      const SizedBox(height: AppSpacing.md),
                      // The temporary password stays visible: whoever
                      // creates the account has to hand it to its owner.
                      AppTextField(
                        key: const Key('user_form_password'),
                        label: 'Contraseña temporal',
                        hint: 'Mínimo 8 caracteres, 1 mayúscula, 1 número',
                        controller: _viewModel.passwordController,
                        validator: _validatePassword,
                      ),
                      if (_viewModel.isSuperAdmin) ...[
                        const SizedBox(height: AppSpacing.md),
                        AppDropdown<String>(
                          key: const Key('user_form_role'),
                          label: 'Rol del usuario (solo superadministrador)',
                          initialValue: _viewModel.selectedRole,
                          items: [
                            for (final role in _creatableRoles)
                              AppDropdownItem(
                                value: role,
                                label: roleLabel(role),
                              ),
                          ],
                          onChanged: (role) {
                            if (role != null) _viewModel.setRole(role);
                          },
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// First and last names: one below the other on a phone and side by side
  /// from there on.
  Widget _buildNames(BuildContext context) {
    final firstName = AppTextField(
      label: 'Nombres',
      hint: 'Nombres',
      controller: _viewModel.firstNameController,
      validator: _validateRequired,
    );
    final lastName = AppTextField(
      label: 'Apellidos',
      hint: 'Apellidos',
      controller: _viewModel.lastNameController,
      validator: _validateRequired,
    );

    if (ResponsiveHelper.isMobile(context)) {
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
      // A message under one of the two must not move the other.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: firstName),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: lastName),
      ],
    );
  }

  /// The bar with the only orange button of the screen: as wide as the
  /// screen on a phone and at the right end from there on.
  Widget _buildSubmitBar(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    final submit = AppButton.primary(
      key: const Key('user_form_submit'),
      label: _viewModel.isEditMode ? 'Actualizar datos' : 'Crear cuenta',
      icon: Icons.save_outlined,
      isLoading: _viewModel.isLoading,
      expand: isMobile,
      onPressed: _handleSubmit,
    );

    return Material(
      color: AppColors.surface,
      shape: const Border(top: BorderSide(color: AppColors.line)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          // The column keeps the bar as tall as its button: AppContent alone
          // would take all the height the screen offers.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppContent(
                child: isMobile
                    ? submit
                    : Align(alignment: Alignment.centerRight, child: submit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _cedulaPattern = RegExp(r'^\d{6,10}$');
final _phonePattern = RegExp(r'^3\d{9}$');
final _emailPattern = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
final _upperCasePattern = RegExp(r'[A-Z]');
final _digitPattern = RegExp(r'[0-9]');

/// A value that only has to be there.
String? _validateRequired(String? value) {
  return value == null || value.trim().isEmpty ? 'Requerido' : null;
}

/// Citizenship card number: 6 to 10 digits.
String? _validateCedula(String? value) {
  if (value == null || value.trim().isEmpty) return 'Requerido';
  if (!_cedulaPattern.hasMatch(value.trim())) {
    return 'Entre 6 y 10 dígitos numéricos';
  }
  return null;
}

/// Colombian mobile number; this form requires it.
String? _validatePhone(String? value) {
  if (value == null || value.trim().isEmpty) return 'Requerido';
  if (!_phonePattern.hasMatch(value.trim())) {
    return 'Debe iniciar con 3 y tener 10 dígitos';
  }
  return null;
}

/// Email address.
String? _validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Requerido';
  if (!_emailPattern.hasMatch(value.trim())) return 'Correo inválido';
  return null;
}

/// Temporary password: 8 characters, a capital letter and a number.
String? _validatePassword(String? value) {
  if (value == null || value.length < 8) return 'Mínimo 8 caracteres';
  if (!value.contains(_upperCasePattern)) return 'Falta mayúscula';
  if (!value.contains(_digitPattern)) return 'Falta número';
  return null;
}
