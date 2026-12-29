import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app_router.dart';
import '../../services/session_service.dart';
import '../../services/url_opener_service.dart';
import '../../view_models/shell_viewmodel.dart';
import 'app_footer.dart';
import 'app_top_bar.dart';

/// The frame every page of the tourist shares: the top bar, the page and the
/// foot.
///
/// The bar stays in place and the page scrolls under it. The foot comes
/// after the page: at the bottom of the window when the page is short, and
/// after its last line when it is long.
///
/// The frame asks [ShellViewModel] what the account offers, how to close
/// the session and how to open an e-mail address or a phone; it calls no
/// service itself. The foot gets those two ways from it, and so does the
/// page inside the frame, with [emailOpenerOf].
class AppShell extends StatefulWidget {
  /// Creates the frame around the [slivers] of a page.
  const AppShell({
    super.key,
    required this.slivers,
    this.categories = const [],
    this.onCategorySelected,
    this.bottomBar,
    this.sessionService,
    this.urlOpenerService,
  });

  /// The page, as the slivers of the one scroll view of the frame. A page
  /// that is a single box wraps it in a `SliverToBoxAdapter`.
  final List<Widget> slivers;

  /// The categories "Experiencias" lists in the bar. Only the page that
  /// holds the catalog has them.
  final List<String> categories;

  /// Shows the packages of a category, or all of them with `null`. Without
  /// it, "Experiencias" leads to the cover.
  final ValueChanged<String?>? onCategorySelected;

  /// A bar fixed at the bottom of the window, for a page whose main action
  /// has to stay within reach on a phone.
  final Widget? bottomBar;

  /// The session the account shows; a test may pass its own.
  final SessionService? sessionService;

  /// Opens the addresses and the phones of the foot; a test may pass its
  /// own. Without it the frame creates one.
  final UrlOpenerService? urlOpenerService;

  /// What opens the mail program for whatever is painted inside the nearest
  /// frame above [context]: called with an address, it asks the ViewModel of
  /// that frame, as the foot does.
  ///
  /// A page takes it while it is inside the frame and may hand it to
  /// something that is painted outside, as a dialog is. Outside a frame it
  /// does nothing.
  static ValueChanged<String> emailOpenerOf(BuildContext context) {
    final shell = context.findAncestorStateOfType<_AppShellState>();
    return shell?._openEmail ?? (_) {};
  }

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final ShellViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ShellViewModel(
      widget.sessionService ?? SessionService.shared,
      widget.urlOpenerService ?? UrlOpenerService(),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Closes the session and goes to the cover, the page anyone can see.
  Future<void> _signOut() async {
    await _viewModel.signOut();
    if (!mounted) return;
    // go() replaces the stack: nothing of the closed session stays below.
    context.go(AppRoutes.home);
  }

  /// Opens the mail program with [address]. Whether it opened is not used:
  /// if it did not, the address is still there to read.
  void _openEmail(String address) {
    _viewModel.openEmail(address);
  }

  /// Opens the dialer with [phone]. If it did not open, the phone is still
  /// there to read.
  void _openPhone(String phone) {
    _viewModel.openPhone(phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: widget.bottomBar,
      body: SafeArea(
        // The foot paints down to the edge of the window by itself.
        bottom: false,
        child: Column(
          children: [
            ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) => AppTopBar(
                isSignedIn: _viewModel.isSignedIn,
                canOpenAdminPanel: _viewModel.canOpenAdminPanel,
                onSignOut: _signOut,
                categories: widget.categories,
                onCategorySelected: widget.onCategorySelected,
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  ...widget.slivers,
                  // Takes the height the page leaves free, so the foot
                  // rests on the bottom of the window under a short page.
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AppFooter(
                        onOpenEmail: _openEmail,
                        onOpenPhone: _openPhone,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
