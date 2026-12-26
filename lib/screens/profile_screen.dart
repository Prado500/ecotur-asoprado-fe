import 'package:flutter/material.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../view_models/profile_viewmodel.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import 'auth_screen.dart';

/// The profile of whoever is signed in: for now, a card and the way to close
/// the session.
///
/// It delegates the session to [ProfileViewModel] and decides where to go
/// once it is closed.
class ProfileScreen extends StatefulWidget {
  /// Holds the session that this screen closes.
  final SessionService? sessionService;

  /// Creates the profile screen; a test may pass its own [sessionService].
  const ProfileScreen({super.key, this.sessionService});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    // Dependency injection: a test may pass its own session service.
    _viewModel = ProfileViewModel(
      widget.sessionService ?? SessionService.shared,
    );

    // Fire-and-forget invocation for future profile data hydration
    _viewModel.loadUserProfile();
  }

  @override
  void dispose() {
    // Release resources safely when the view is popped
    _viewModel.dispose();
    super.dispose();
  }

  void _handleLogout() async {
    // Delegate the business logic to the ViewModel
    await _viewModel.performLogout();

    // Security check to prevent Context exceptions
    if (!mounted) return;

    // Purge the navigation stack and redirect to Login
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Mi perfil'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: AppContent.form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_outlined,
                        size: AppSizes.iconLarge,
                        color: AppColors.inkMuted,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Text(
                        'Usuario del sistema',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h2,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Configuración y cuenta',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton.secondary(
                  label: 'Cerrar sesión',
                  icon: Icons.logout_outlined,
                  isDanger: true,
                  onPressed: _handleLogout,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
