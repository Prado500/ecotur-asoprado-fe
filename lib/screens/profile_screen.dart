import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../models/reservation_model.dart';
import '../models/user_model.dart';
import '../services/reservation_service.dart';
import '../services/session_service.dart';
import '../services/url_opener_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/date_formatter.dart';
import '../utils/labels.dart';
import '../utils/validators.dart';
import '../view_models/profile_viewmodel.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_footer.dart';
import '../widgets/common/app_link.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/common/app_text_field.dart';

/// The profile of whoever is signed in: the account as the API gives it, in
/// a form that changes its names and its phone, the way to close the session
/// and, for a tourist, the way to delete the account. The e-mail address is
/// only read, as the ID number is; a tourist is told who can change it.
///
/// It paints the state of [ProfileViewModel] and decides where to go: to
/// the cover after the session is closed, with a notice when it was closed
/// because the account was deleted, and to a reservation that has to be
/// cancelled before deleting the account (ADR-0013). What goes wrong is
/// painted next to the form, never floating.
class ProfileScreen extends StatefulWidget {
  /// Creates the profile screen; a test may pass its own services.
  const ProfileScreen({
    super.key,
    this.userService,
    this.reservationService,
    this.sessionService,
    this.urlOpenerService,
  });

  /// Brings, changes and deletes the account; a test may pass its own.
  final UserService? userService;

  /// Says which reservations are active before the account is deleted; a
  /// test may pass its own.
  final ReservationService? reservationService;

  /// The session this screen closes; a test may pass its own.
  final SessionService? sessionService;

  /// Opens the mail program to write to ASOPRADO; a test may pass its own.
  final UrlOpenerService? urlOpenerService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  /// Height of a placeholder: about the one of a field with its label.
  static const double _skeletonHeight = 72;

  /// How many placeholders stand for the form while the account loads.
  static const int _skeletonCount = 4;

  final _formKey = GlobalKey<FormState>();
  final Map<ProfileField, TextEditingController> _controllers = {
    for (final field in ProfileField.values) field: TextEditingController(),
  };

  late final ProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel(
      widget.userService ?? UserService(),
      widget.reservationService ?? ReservationService(),
      widget.sessionService ?? SessionService.shared,
    );
    _load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Asks for the account and writes its values in the form.
  Future<void> _load() async {
    await _viewModel.loadProfile();
    if (!mounted) return;
    _fillForm();
  }

  /// Writes the values of the account in the form, over what was typed.
  void _fillForm() {
    final user = _viewModel.user;
    if (user == null) return;
    _controllers[ProfileField.firstName]!.text = user.firstName;
    _controllers[ProfileField.lastName]!.text = user.lastName;
    _controllers[ProfileField.phone]!.text = user.phone ?? '';
  }

  /// Sends what changed. Once it is saved, the form shows the account as the
  /// API saved it.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final result = await _viewModel.save(
      firstName: _controllers[ProfileField.firstName]!.text,
      lastName: _controllers[ProfileField.lastName]!.text,
      phone: _controllers[ProfileField.phone]!.text,
    );
    if (mounted && result == ProfileSaveResult.saved) _fillForm();
  }

  /// Closes the session and goes to the cover, the page anyone can see.
  Future<void> _signOut() async {
    await _viewModel.signOut();
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  /// Deletes the account, unless it still has active reservations or nobody
  /// knows whether it has: deleting it would leave them holding their day,
  /// with no one able to cancel them.
  Future<void> _deleteAccount() async {
    final active = await _viewModel.fetchActiveReservations();
    if (active == null || !mounted) return;
    if (active.isEmpty) return _confirmDeletion();

    final cancellable = _viewModel.cancellableAmong(active);
    return cancellable.isEmpty
        ? _askToWaitForTomorrow()
        : _askToCancelFirst(cancellable);
  }

  /// Says that the only reservations are for today, which can no longer be
  /// cancelled, and when the account can be deleted.
  Future<void> _askToWaitForTomorrow() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('profile_reservation_today'),
        scrollable: true,
        title: const Text('Tienes una reserva para hoy'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
          child: const Text(
            'Las reservas del mismo día ya no se pueden cancelar. Podrás '
            'eliminar tu cuenta a partir de mañana.',
          ),
        ),
        actions: [
          AppButton.secondary(
            key: const Key('profile_reservation_today_close'),
            label: 'Entendido',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  /// Asks to cancel the [cancellable] reservations first and, with a yes,
  /// goes to the only one there is or, when there are more, to the list.
  Future<void> _askToCancelFirst(List<Reservation> cancellable) async {
    final only = cancellable.length == 1 ? cancellable.single : null;
    final goesToThem = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('profile_cancel_first'),
        scrollable: true,
        title: Text(
          only != null
              ? 'Primero cancela tu reserva'
              : 'Primero cancela tus reservas',
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
          child: Text(
            only != null
                ? 'Tienes una para el ${formatLongDate(only.reservationDate)}. '
                      'Eliminar tu cuenta no la cancela, y después ya no '
                      'podrías hacerlo.'
                : 'Tienes reservas activas, pagadas o por pagar. Eliminar tu '
                      'cuenta no las cancela, y después ya no podrías '
                      'hacerlo.',
          ),
        ),
        actions: [
          AppButton.text(
            key: const Key('profile_cancel_first_close'),
            label: 'Ahora no',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton.primary(
            key: const Key('profile_cancel_first_open'),
            label: only != null ? 'Ver mi reserva' : 'Ver mis reservas',
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (goesToThem != true || !mounted) return;
    context.go(
      only != null ? AppRoutes.reservation(only.id) : AppRoutes.myReservations,
    );
  }

  /// Asks whether to delete the account, saying what cannot be undone from
  /// here, and, with a yes, deletes it. The cover then shows what the API
  /// said about it.
  Future<void> _confirmDeletion() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        // With large system text on a small phone the dialog scrolls and
        // its buttons stay in view.
        scrollable: true,
        title: const Text('¿Eliminar tu cuenta?'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
          child: const Text(
            'No podrás volver a entrar ni crear otra cuenta con este correo '
            'o esta cédula. Si después quieres recuperarla, escríbenos a '
            '${AppFooter.contactEmail}.',
          ),
        ),
        actions: [
          AppButton.text(
            key: const Key('profile_delete_cancel'),
            label: 'Cancelar',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton.secondary(
            key: const Key('profile_delete_confirm'),
            label: _deleteLabel,
            isDanger: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final message = await _viewModel.deleteAccount();
    if (message == null || !mounted) return;
    context.go(AppRoutes.home, extra: EntryNotice(message));
  }

  /// What the button that deletes the account says, here and in its dialog.
  static const String _deleteLabel = 'Eliminar mi cuenta';

  @override
  Widget build(BuildContext context) {
    return AppShell(
      sessionService: widget.sessionService,
      urlOpenerService: widget.urlOpenerService,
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
                    child: AppBackButton(key: Key('profile_back')),
                  ),
                ),
              ),
              // The profile is one column of form, also on a desktop.
              AppContent.form(
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.xxs,
                    bottom: AppSpacing.section,
                  ),
                  child: ListenableBuilder(
                    listenable: _viewModel,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          header: true,
                          child: const Text(
                            'Mi perfil',
                            style: AppTextStyles.h1,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _buildState(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The account, in the one of its three states it is in. There is no
  /// empty one: whoever is signed in has an account.
  Widget _buildState() {
    final user = _viewModel.user;
    final loadError = _viewModel.loadErrorMessage;

    if (user != null) return _buildAccount(user);
    if (loadError != null) {
      return AppErrorState(
        key: const Key('profile_error'),
        message: loadError,
        onRetry: _load,
      );
    }
    return const AppSkeletonList(
      key: Key('profile_loading'),
      itemHeight: _skeletonHeight,
      count: _skeletonCount,
    );
  }

  Widget _buildAccount(UserModel user) {
    final deleteError = _viewModel.deleteErrorMessage;
    // While one request runs the other actions wait for it.
    final isRemoving =
        _viewModel.isCheckingReservations || _viewModel.isDeleting;
    final isBusy = _viewModel.isSaving || isRemoving;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _AccountFact(caption: 'Cédula', value: user.cedula),
        _AccountFact(caption: 'Tipo de cuenta', value: roleLabel(user.role)),
        _AccountFact(caption: 'Correo electrónico', value: user.email),
        if (_viewModel.isTourist) const _EmailChangeContact(),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              _buildField(
                ProfileField.firstName,
                label: 'Nombres',
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.givenName],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(Validators.nameMaxLength),
                ],
              ),
              _buildField(
                ProfileField.lastName,
                label: 'Apellidos',
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.familyName],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(Validators.nameMaxLength),
                ],
              ),
              _buildField(
                ProfileField.phone,
                label: 'Celular (opcional)',
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(Validators.phoneLength),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ..._buildSaveNotice(),
        AppButton.primary(
          key: const Key('profile_save'),
          label: 'Guardar cambios',
          expand: true,
          isLoading: _viewModel.isSaving,
          onPressed: isBusy ? null : _save,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Divider(),
        ),
        AppButton.secondary(
          key: const Key('profile_sign_out'),
          label: 'Cerrar sesión',
          icon: Icons.logout_outlined,
          expand: true,
          onPressed: isBusy ? null : _signOut,
        ),
        if (_viewModel.canDeleteAccount) ...[
          const SizedBox(height: AppSpacing.md),
          if (deleteError != null) ...[
            AppNotice(
              key: const Key('profile_delete_error'),
              type: AppNoticeType.error,
              message: deleteError,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton.secondary(
            key: const Key('profile_delete'),
            label: _deleteLabel,
            icon: Icons.delete_outlined,
            isDanger: true,
            expand: true,
            isLoading: isRemoving,
            onPressed: isBusy ? null : _deleteAccount,
          ),
        ],
      ],
    );
  }

  /// What became of the last attempt to save, next to the button that
  /// saves. A value the API rejected by its name says so under its field
  /// instead.
  List<Widget> _buildSaveNotice() {
    final saveError = _viewModel.saveErrorMessage;

    final AppNotice? notice = switch (_viewModel.saveResult) {
      ProfileSaveResult.saved => const AppNotice(
        key: Key('profile_saved'),
        type: AppNoticeType.success,
        message: 'Guardamos tus datos.',
      ),
      ProfileSaveResult.unchanged => const AppNotice(
        key: Key('profile_unchanged'),
        message: 'No cambiaste ningún dato.',
      ),
      ProfileSaveResult.failed when saveError != null => AppNotice(
        key: const Key('profile_save_error'),
        type: AppNoticeType.error,
        message: saveError,
      ),
      _ => null,
    };

    return [
      if (notice != null) ...[
        Semantics(liveRegion: true, child: notice),
        const SizedBox(height: AppSpacing.md),
      ],
    ];
  }

  /// One input of the form. Its rule and what the API said about it come
  /// from the ViewModel.
  Widget _buildField(
    ProfileField field, {
    required String label,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Iterable<String> autofillHints = const <String>[],
    List<TextInputFormatter>? inputFormatters,
  }) {
    return AppTextField(
      key: Key('profile_${field.name}'),
      label: label,
      controller: _controllers[field]!,
      validator: (value) => _viewModel.validate(field, value),
      errorText: _viewModel.rejectionOf(field),
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      onChanged: (_) => _viewModel.onFieldEdited(field),
    );
  }
}

/// Who a tourist writes to for another e-mail address. The address of
/// ASOPRADO is a link that asks the frame around the page to open the mail
/// program, as the foot does.
class _EmailChangeContact extends StatelessWidget {
  const _EmailChangeContact();

  @override
  Widget build(BuildContext context) {
    final openEmail = AppShell.emailOpenerOf(context);

    // The address goes on to the next line where both do not fit in one.
    return Wrap(
      spacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Para cambiarlo, escríbenos a',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
        ),
        AppLink(
          key: const Key('profile_email_contact'),
          label: AppFooter.contactEmail,
          onTap: () => openEmail(AppFooter.contactEmail),
        ),
      ],
    );
  }
}

/// A value of the account that cannot be changed here: what it is, and the
/// value under it, so neither runs out of width with large system text. A
/// screen reader says both at once.
class _AccountFact extends StatelessWidget {
  const _AccountFact({required this.caption, required this.value});

  final String caption;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              caption,
              style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
            ),
            Text(value, style: AppTextStyles.bodyStrong),
          ],
        ),
      ),
    );
  }
}
