import 'package:flutter/material.dart';
import '../models/tourist_service_model.dart';
import '../models/user_model.dart';
import '../services/catalog_service.dart';
import '../services/user_service.dart' as user_api;
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../utils/ui_helpers.dart';
import '../view_models/admin_kanban_viewmodel.dart';
import '../widgets/admin/admin_bottom_nav_bar.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_skeleton.dart';
import 'admin_create_package_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_user_form_screen.dart';
import 'audit_log_screen.dart';
import 'catalog_screen.dart';

/// The board of the administrator, for packages or for users.
///
/// It lays the records out in columns by state (deleted, waiting to be
/// activated and active) next to the way into the audit log. Each card opens
/// a sheet with what can be done to that record in its state.
class AdminKanbanScreen extends StatefulWidget {
  /// Which board this is: `'paquetes'` or `'usuarios'`.
  final String entityType;

  /// Brings and changes the packages; a test may pass its own.
  final CatalogService? catalogService;

  /// Brings and changes the users; a test may pass its own.
  final user_api.UserService? userService;

  /// Creates the board of [entityType]; a test may pass its own services.
  const AdminKanbanScreen({
    super.key,
    required this.entityType,
    this.catalogService,
    this.userService,
  });

  @override
  State<AdminKanbanScreen> createState() => _AdminKanbanScreenState();
}

class _AdminKanbanScreenState extends State<AdminKanbanScreen> {
  /// Width of a column where the four do not fit side by side. At 375 px it
  /// leaves the edge of the next column in sight.
  static const double _columnWidth = 280;

  /// Height of the block that holds the place of a card while the board
  /// loads.
  static const double _cardSkeletonHeight = 120;

  late final AdminKanbanViewModel _viewModel;
  late final bool isPackage;

  @override
  void initState() {
    super.initState();
    isPackage = widget.entityType == 'paquetes';

    _viewModel = AdminKanbanViewModel(
      widget.catalogService ?? CatalogService(),
      widget.userService ?? user_api.UserService(),
      widget.entityType,
    );
    _viewModel.addListener(_onViewModelChange);
    _viewModel.loadKanbanBoard();
  }

  void _onViewModelChange() {
    if (_viewModel.errorMessage != null) {
      UIHelpers.showSnackBar(context, _viewModel.errorMessage!, isError: true);
      _viewModel.consumeMessages();
    }
    if (_viewModel.successMessage != null) {
      UIHelpers.showSnackBar(
        context,
        _viewModel.successMessage!,
        isError: false,
      );
      _viewModel.consumeMessages();
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChange);
    _viewModel.dispose();
    super.dispose();
  }

  /// Opens the form that creates a package or a user, and loads the board
  /// again if something was created.
  Future<void> _openCreateForm() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => isPackage
            ? const AdminCreatePackageScreen()
            : const AdminUserFormScreen(),
      ),
    );
    if (created == true) _viewModel.loadKanbanBoard();
  }

  /// Opens the form of [service], and loads the board again if it changed.
  Future<void> _editPackage(TouristService service) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AdminCreatePackageScreen(serviceToEdit: service),
      ),
    );
    if (updated == true) _viewModel.loadKanbanBoard();
  }

  /// Opens the form of [user], and loads the board again if it changed.
  Future<void> _editUser(UserModel user) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AdminUserFormScreen(userToEdit: user),
      ),
    );
    if (updated == true) _viewModel.loadKanbanBoard();
  }

  void _openPublicCatalog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CatalogScreen()),
    );
  }

  void _openAuditLog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AuditLogScreen()),
    );
  }

  void _closeBoard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
    );
  }

  /// Searching inside a column does not exist yet: the button says so.
  void _announceSearch() {
    UIHelpers.showSnackBar(
      context,
      'Módulo de búsqueda en construcción.',
      isError: false,
    );
  }

  /// Opens the sheet with what can be done to [service] while it is in the
  /// column [columnType].
  void _openPackageActions(TouristService service, String columnType) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => _ActionSheet(
        title: 'Acciones del paquete',
        name: service.name,
        actions: [
          if (columnType == 'activos' || columnType == 'inactivos') ...[
            _SheetAction(
              icon: Icons.edit_outlined,
              label: 'Editar detalles',
              onTap: () => _editPackage(service),
            ),
            if (columnType == 'activos')
              _SheetAction(
                icon: Icons.pause_circle_outlined,
                label: 'Desactivar (pasa a Por activar)',
                onTap: () => _viewModel.mutatePackageState(
                  service,
                  PackageAction.deactivate,
                ),
              )
            else
              _SheetAction(
                icon: Icons.play_circle_outlined,
                label: 'Activar (se publica en el catálogo)',
                onTap: () => _viewModel.mutatePackageState(
                  service,
                  PackageAction.activate,
                ),
              ),
            _SheetAction(
              icon: Icons.delete_outlined,
              label: 'Eliminar (pasa a Eliminados)',
              isDanger: true,
              onTap: () => _viewModel.mutatePackageState(
                service,
                PackageAction.softDelete,
              ),
            ),
          ] else if (columnType == 'eliminados')
            _SheetAction(
              icon: Icons.restore_outlined,
              label: 'Recuperar paquete',
              onTap: () =>
                  _viewModel.mutatePackageState(service, PackageAction.recover),
            ),
        ],
      ),
    );
  }

  /// Opens the sheet with what can be done to [user] while it is in the
  /// column [columnType].
  void _openUserActions(UserModel user, String columnType) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => _ActionSheet(
        title: 'Acciones del usuario',
        name: user.fullName,
        actions: [
          if (columnType == 'activos' || columnType == 'inactivos') ...[
            _SheetAction(
              icon: Icons.edit_outlined,
              label: 'Editar perfil',
              onTap: () => _editUser(user),
            ),
            if (columnType == 'activos')
              _SheetAction(
                icon: Icons.block_outlined,
                label: 'Suspender acceso (desactivar)',
                onTap: () =>
                    _viewModel.mutateUserState(user, UserAction.deactivate),
              )
            else
              _SheetAction(
                icon: Icons.check_circle_outlined,
                label: 'Activar cuenta',
                onTap: () =>
                    _viewModel.mutateUserState(user, UserAction.activate),
              ),
            _SheetAction(
              icon: Icons.delete_outlined,
              label: 'Eliminar (pasa a Eliminados)',
              isDanger: true,
              onTap: () =>
                  _viewModel.mutateUserState(user, UserAction.softDelete),
            ),
          ] else if (columnType == 'eliminados')
            _SheetAction(
              icon: Icons.restore_outlined,
              label: 'Recuperar cuenta de usuario',
              onTap: () => _viewModel.mutateUserState(user, UserAction.recover),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // The board is reached both from the home, with a screen to go back
        // to, and from the bottom bar, which replaces the screen.
        leading: (ModalRoute.canPopOf(context) ?? false)
            ? const AppBackButton()
            : null,
        title: Text(isPackage ? 'Gestión de paquetes' : 'Gestión de usuarios'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Cerrar',
            icon: const Icon(Icons.close_outlined),
            constraints: const BoxConstraints(
              minWidth: AppSizes.touchTarget,
              minHeight: AppSizes.touchTarget,
            ),
            onPressed: _closeBoard,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            AppContent(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: _buildActions(context),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) => _buildBoard(context),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdminBottomNavBar(currentIndex: isPackage ? 1 : 2),
    );
  }

  /// The actions of the board: create a record and, for packages, see the
  /// catalog as a tourist does. On a phone each one takes the whole width.
  Widget _buildActions(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    final create = AppButton.primary(
      label: isPackage ? 'Crear paquete' : 'Crear usuario',
      icon: Icons.add_outlined,
      expand: isMobile,
      onPressed: _openCreateForm,
    );
    final publicCatalog = AppButton.secondary(
      key: const Key('kanban_public_catalog'),
      label: 'Catálogo público',
      icon: Icons.public_outlined,
      expand: isMobile,
      onPressed: _openPublicCatalog,
    );

    if (isMobile) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          create,
          if (isPackage) ...[
            const SizedBox(height: AppSpacing.xs),
            publicCatalog,
          ],
        ],
      );
    }

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [create, if (isPackage) publicCatalog],
    );
  }

  /// The four columns: side by side inside the content width on a desktop,
  /// and in a strip that scrolls sideways where they do not fit.
  Widget _buildBoard(BuildContext context) {
    final columns = [
      _KanbanColumn(
        key: const Key('kanban_column_auditar'),
        title: 'Auditar',
        child: Align(
          alignment: Alignment.topCenter,
          child: AppButton.secondary(
            label: 'Ver historial completo',
            expand: true,
            onPressed: _openAuditLog,
          ),
        ),
      ),
      _buildRecordColumn(
        columnType: 'eliminados',
        title: 'Eliminados',
        packages: _viewModel.deletedPackages,
        users: _viewModel.deletedUsers,
        announceLoading: true,
      ),
      _buildRecordColumn(
        columnType: 'inactivos',
        title: 'Por activar',
        packages: _viewModel.inactivePackages,
        users: _viewModel.inactiveUsers,
      ),
      _buildRecordColumn(
        columnType: 'activos',
        title: 'Activos',
        packages: _viewModel.activePackages,
        users: _viewModel.activeUsers,
      ),
    ];

    if (ResponsiveHelper.isDesktop(context)) {
      return AppContent(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, column) in columns.indexed) ...[
              if (index > 0) const SizedBox(width: AppSpacing.md),
              Expanded(child: column),
            ],
          ],
        ),
      );
    }

    // The strip keeps the same side margin as the rest of the page.
    final margin = ResponsiveHelper.isMobile(context)
        ? AppSpacing.md
        : AppSpacing.xl;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, column) in columns.indexed) ...[
            if (index > 0) const SizedBox(width: AppSpacing.md),
            SizedBox(width: _columnWidth, child: column),
          ],
        ],
      ),
    );
  }

  /// One column of records in the state [columnType]. This board shows either
  /// [packages] or [users]; the other list is ignored. While the board loads,
  /// the column keeps its title and shows the loading placeholders; a screen
  /// reader only announces the column that sets [announceLoading].
  Widget _buildRecordColumn({
    required String columnType,
    required String title,
    required List<TouristService> packages,
    required List<UserModel> users,
    bool announceLoading = false,
  }) {
    final count = isPackage ? packages.length : users.length;
    final isLoading = _viewModel.isLoading;
    const skeleton = AppSkeletonList(itemHeight: _cardSkeletonHeight);

    return _KanbanColumn(
      key: Key('kanban_column_$columnType'),
      title: title,
      count: isLoading ? null : count,
      footer: Center(
        child: IconButton(
          tooltip: 'Buscar',
          icon: const Icon(Icons.search_outlined),
          color: AppColors.inkMuted,
          constraints: const BoxConstraints(
            minWidth: AppSizes.touchTarget,
            minHeight: AppSizes.touchTarget,
          ),
          onPressed: _announceSearch,
        ),
      ),
      child: isLoading
          ? (announceLoading
                ? skeleton
                : const ExcludeSemantics(child: skeleton))
          : ListView.separated(
              // Each column scrolls on its own.
              primary: false,
              itemCount: count,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) => isPackage
                  ? _PackageCard(
                      service: packages[index],
                      onInspect: () =>
                          _openPackageActions(packages[index], columnType),
                    )
                  : _UserCard(
                      user: users[index],
                      onInspect: () =>
                          _openUserActions(users[index], columnType),
                    ),
            ),
    );
  }
}

/// One column of the board: its title, how many records it holds and, below,
/// what it shows. It has no box of its own: the cards sit on the page.
class _KanbanColumn extends StatelessWidget {
  final String title;

  /// Records in the column. With null no number is shown.
  final int? count;

  /// What the column shows under its title; it takes the height that is left.
  final Widget child;

  /// What stays at the foot of the column, under [child].
  final Widget? footer;

  const _KanbanColumn({
    super.key,
    required this.title,
    required this.child,
    this.count,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The same height with and without the number, so the first card of
        // every column starts on the same line.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
          child: Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.h3)),
              if (count != null) ...[
                const SizedBox(width: AppSpacing.xs),
                _CountBadge(count: count!),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(child: child),
        ?footer,
      ],
    );
  }
}

/// The number of records of a column, next to its title.
class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.pill,
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          '$count',
          style: AppTextStyles.labelStrong.copyWith(color: AppColors.inkMuted),
        ),
      ),
    );
  }
}

/// Space inside a card of the board. The button sits closer to the corner
/// than the texts because it brings its own margin.
const EdgeInsets _cardPadding = EdgeInsets.fromLTRB(
  AppSpacing.md,
  AppSpacing.md,
  AppSpacing.xs,
  AppSpacing.xs,
);

/// A package on the board: its name, its category and the way to its actions.
/// The texts can be selected, to copy them.
class _PackageCard extends StatelessWidget {
  final TouristService service;
  final VoidCallback onInspect;

  const _PackageCard({required this.service, required this.onInspect});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: _cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SelectableText(
            service.name,
            maxLines: 2,
            style: AppTextStyles.bodyStrong,
          ),
          if (service.category.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            SelectableText(
              categoryLabel(service.category),
              style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
            ),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: AppButton.text(label: 'Inspeccionar', onPressed: onInspect),
          ),
        ],
      ),
    );
  }
}

/// A user on the board: the name, the e-mail and the way to the actions. The
/// icon tells an administrator from any other account, and the texts can be
/// selected, to copy them.
class _UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onInspect;

  const _UserCard({required this.user, required this.onInspect});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: _cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                user.role == 'admin'
                    ? Icons.shield_outlined
                    : Icons.person_outlined,
                size: AppSizes.iconSmall,
                color: AppColors.inkMuted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: SelectableText(
                  user.fullName,
                  maxLines: 1,
                  style: AppTextStyles.bodyStrong,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          SelectableText(
            user.email,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: AppButton.text(label: 'Inspeccionar', onPressed: onInspect),
          ),
        ],
      ),
    );
  }
}

/// The sheet of a record: what it is, its name and the list of its actions.
/// Its shape and colour come from the theme.
class _ActionSheet extends StatelessWidget {
  final String title;
  final String name;
  final List<Widget> actions;

  const _ActionSheet({
    required this.title,
    required this.name,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.labelStrong.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(name, style: AppTextStyles.h3),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// One action of an [_ActionSheet]. A tap closes the sheet and then does the
/// action; [isDanger] marks the one that deletes.
class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? AppColors.danger : null;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      leading: Icon(icon),
      iconColor: color,
      textColor: color,
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}
