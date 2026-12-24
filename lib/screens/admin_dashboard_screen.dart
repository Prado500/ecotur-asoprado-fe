import 'package:ecotur_app/screens/admin_kanban_screen.dart';
import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/responsive_helper.dart';
import '../utils/ui_helpers.dart';
import '../view_models/admin_dashboard_viewmodel.dart';
import '../widgets/admin/admin_bottom_nav_bar.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_skeleton.dart';
import 'profile_screen.dart';

/// The home of the administrator: a greeting and the three places to go from
/// there (packages, users and the other options).
///
/// It only asks for the name to greet with. While that request runs it shows
/// the loading placeholders; if it fails, the ViewModel falls back to a
/// generic name and the error is told in a floating notice.
class AdminDashboardScreen extends StatefulWidget {
  /// Brings the profile of whoever is signed in; a test may pass its own.
  final UserService? userService;

  /// Creates the administrator home; a test may pass its own [userService].
  const AdminDashboardScreen({super.key, this.userService});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  /// Height of the block that holds the place of a card in a column while
  /// the name loads.
  static const double _rowSkeletonHeight = 56;

  /// Height of the block that holds the place of a card in a row of three.
  static const double _tileSkeletonHeight = 136;

  /// How long the question under the greeting takes to slide in.
  static const Duration _entryDuration = Duration(milliseconds: 800);

  late final AdminDashboardViewModel _viewModel;
  late final AnimationController _animController;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _viewModel = AdminDashboardViewModel(widget.userService ?? UserService());
    _viewModel.addListener(_onViewModelChange);

    _animController = AnimationController(
      vsync: this,
      duration: _entryDuration,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );

    _initializeHub();
  }

  /// Asks for the profile and, once the greeting can be painted, lets the
  /// question under it slide in.
  Future<void> _initializeHub() async {
    await _viewModel.loadAdminProfile();
    if (mounted) {
      _animController.forward();
    }
  }

  void _onViewModelChange() {
    if (_viewModel.errorMessage != null) {
      UIHelpers.showSnackBar(context, _viewModel.errorMessage!, isError: true);
      _viewModel.clearError();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _viewModel.removeListener(_onViewModelChange);
    _viewModel.dispose();
    super.dispose();
  }

  void _openPackages() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminKanbanScreen(entityType: 'paquetes'),
      ),
    );
  }

  void _openUsers() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminKanbanScreen(entityType: 'usuarios'),
      ),
    );
  }

  void _openOptions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppContent(
              child: Padding(
                padding: EdgeInsets.only(top: AppSpacing.xl),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _VersionLabel(),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: AppContent(
                    child: ListenableBuilder(
                      listenable: _viewModel,
                      builder: (context, _) => _viewModel.isLoading
                          ? _buildSkeleton(context)
                          : _buildHub(context),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 0),
    );
  }

  /// The greeting, the question under it and the three cards.
  Widget _buildHub(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);

    final cards = [
      _HubCard(
        key: const Key('dashboard_packages'),
        title: 'Administrar paquetes',
        icon: Icons.inventory_2_outlined,
        isWide: isDesktop,
        onTap: _openPackages,
      ),
      _HubCard(
        key: const Key('dashboard_users'),
        title: 'Administrar usuarios',
        icon: Icons.people_outlined,
        isWide: isDesktop,
        onTap: _openUsers,
      ),
      _HubCard(
        key: const Key('dashboard_options'),
        title: 'Opciones adicionales',
        icon: Icons.settings_outlined,
        isWide: isDesktop,
        onTap: _openOptions,
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Hola, ${_viewModel.firstName}',
          key: const Key('dashboard_greeting'),
          textAlign: TextAlign.center,
          style: AppTextStyles.h1,
        ),
        const SizedBox(height: AppSpacing.xs),
        SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _animController,
            child: Text(
              '¿Qué haremos hoy?',
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        if (isDesktop)
          // The tallest card sets the height of the three.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, card) in cards.indexed) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.xl),
                  Expanded(child: card),
                ],
              ],
            ),
          )
        else
          for (final (index, card) in cards.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.sm),
            card,
          ],
      ],
    );
  }

  /// Grey blocks laid out like the three cards: in a row on a desktop, one
  /// below the other on a phone. A screen reader announces them once.
  Widget _buildSkeleton(BuildContext context) {
    if (!ResponsiveHelper.isDesktop(context)) {
      return const AppSkeletonList(itemHeight: _rowSkeletonHeight);
    }

    const block = AppSkeletonList(itemHeight: _tileSkeletonHeight, count: 1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: index == 0 ? block : const ExcludeSemantics(child: block),
          ),
        ],
      ],
    );
  }
}

/// The version of the client, in the top corner of the home.
class _VersionLabel extends StatelessWidget {
  const _VersionLabel();

  @override
  Widget build(BuildContext context) {
    return Text(
      'V 0.2.0',
      style: AppTextStyles.labelStrong.copyWith(color: AppColors.inkMuted),
    );
  }
}

/// One of the places the administrator can go from the home.
///
/// In a row of cards ([isWide]) the icon sits over the title; in a column the
/// card is a line with the icon, the title and an arrow.
class _HubCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isWide;
  final VoidCallback onTap;

  const _HubCard({
    super.key,
    required this.title,
    required this.icon,
    required this.isWide,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: AppSizes.iconLarge, color: AppColors.forest),
            const SizedBox(height: AppSpacing.md),
            Text(title, textAlign: TextAlign.center, style: AppTextStyles.h3),
          ],
        ),
      );
    }

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.forest),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(title, style: AppTextStyles.h3)),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.chevron_right_outlined, color: AppColors.inkMuted),
        ],
      ),
    );
  }
}
