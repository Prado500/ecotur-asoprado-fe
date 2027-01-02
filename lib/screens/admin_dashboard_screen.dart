import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/session_service.dart';
import '../services/url_opener_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/responsive_helper.dart';
import '../view_models/admin_dashboard_viewmodel.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/common/app_top_bar.dart';

/// The home of the administration: a greeting and the way to the
/// reservations, the packages, the users and the audit log.
///
/// It only asks for the name to greet with, and only the greeting waits for
/// it. Without a name it greets all the same, and says nothing of it.
class AdminDashboardScreen extends StatefulWidget {
  /// Creates the home; a test may pass its own services.
  const AdminDashboardScreen({
    super.key,
    this.userService,
    this.sessionService,
    this.urlOpenerService,
  });

  /// Brings the profile of whoever is signed in; a test may pass its own.
  final UserService? userService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  /// Opens the addresses of the foot; a test may pass its own.
  final UrlOpenerService? urlOpenerService;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  /// Size of the block that holds the place of the greeting: about the one
  /// of a short name.
  static const double _greetingSkeletonHeight = 36;
  static const double _greetingSkeletonWidth = 200;

  late final AdminDashboardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AdminDashboardViewModel(widget.userService ?? UserService())
      ..loadAdminProfile();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      adminSection: AdminSection.panel,
      sessionService: widget.sessionService,
      urlOpenerService: widget.urlOpenerService,
      userService: widget.userService,
      slivers: [
        SliverToBoxAdapter(
          child: AppContent(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListenableBuilder(
                    listenable: _viewModel,
                    builder: (context, _) => _buildGreeting(),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '¿Qué haremos hoy?',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _buildPlaces(context),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    if (_viewModel.isLoading) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: AppSkeleton(
          height: _greetingSkeletonHeight,
          width: _greetingSkeletonWidth,
        ),
      );
    }

    final firstName = _viewModel.firstName;
    return Semantics(
      header: true,
      child: Text(
        firstName.isEmpty ? 'Hola' : 'Hola, $firstName',
        key: const Key('dashboard_greeting'),
        style: AppTextStyles.h1,
      ),
    );
  }

  /// The places to go: two by two from 900 px, one under another below.
  Widget _buildPlaces(BuildContext context) {
    const reservations = _PlaceCard(
      key: Key('dashboard_reservations'),
      section: AdminSection.reservations,
    );
    const packages = _PlaceCard(
      key: Key('dashboard_packages'),
      section: AdminSection.packages,
    );
    const users = _PlaceCard(
      key: Key('dashboard_users'),
      section: AdminSection.users,
    );
    const audit = _PlaceCard(
      key: Key('dashboard_audit'),
      section: AdminSection.audit,
    );

    if (!ResponsiveHelper.isDesktop(context)) {
      return const Column(
        spacing: AppSpacing.sm,
        children: [reservations, packages, users, audit],
      );
    }
    return const Column(
      spacing: AppSpacing.md,
      children: [
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(child: reservations),
            Expanded(child: packages),
          ],
        ),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(child: users),
            Expanded(child: audit),
          ],
        ),
      ],
    );
  }
}

/// The way to one place of the administration, with the name and the icon it
/// has in the bar.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({super.key, required this.section});

  final AdminSection section;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.go(section.address),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Icon(section.icon, color: AppColors.forest),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(section.label, style: AppTextStyles.h3)),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.chevron_right_outlined, color: AppColors.inkMuted),
        ],
      ),
    );
  }
}
