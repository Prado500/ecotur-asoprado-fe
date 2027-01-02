import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import '../../app_router.dart';
import '../../services/session_service.dart';
import '../../services/url_opener_service.dart';
import '../../services/user_service.dart';
import '../../view_models/legal_text_viewmodel.dart';
import '../../view_models/shell_viewmodel.dart';
import 'app_footer.dart';
import 'app_top_bar.dart';
import 'legal_text_sheet.dart';

/// The frame the pages of the client share, the tourist's and the ones of the
/// administration: the top bar, the page and the foot.
///
/// The bar stays in place and the page scrolls under it. The foot comes
/// after the page: at the bottom of the window when the page is short, and
/// after its last line when it is long.
///
/// The frame asks [ShellViewModel] what the account offers, how to close
/// the session and how to open an e-mail address or a phone; it calls no
/// service itself. The foot gets those two ways from it, and so does the
/// page inside the frame, with [emailOpenerOf]. The two legal texts the
/// foot links to open over the page, in a sheet of their own.
class AppShell extends StatefulWidget {
  /// Creates the frame around the [slivers] of a page.
  const AppShell({
    super.key,
    required this.slivers,
    this.showsNavigation = true,
    this.adminSection,
    this.categories = const [],
    this.onCategorySelected,
    this.bottomBar,
    this.sessionService,
    this.urlOpenerService,
    this.userService,
  });

  /// The page, as the slivers of the one scroll view of the frame. A page
  /// that is a single box wraps it in a `SliverToBoxAdapter`.
  final List<Widget> slivers;

  /// Whether the bar carries "Experiencias" and the account beside the logo.
  /// A page that asks for one thing leaves them out.
  final bool showsNavigation;

  /// The place of the administration the page belongs to, or `null` for any
  /// other page. With it the bar carries the five places of the
  /// administration instead of "Experiencias".
  final AdminSection? adminSection;

  /// The categories "Experiencias" lists in the bar. Only the page that
  /// holds the catalog has them.
  final List<String> categories;

  /// Shows the packages of a category, or all of them with `null`. Without
  /// it, "Experiencias" leads to the cover.
  final ValueChanged<String?>? onCategorySelected;

  /// A bar for a page whose main action has to stay within reach on a
  /// phone. It goes along at the bottom of the window while there is page
  /// left to read, and stops on top of the foot when the foot arrives.
  final Widget? bottomBar;

  /// The session the account shows; a test may pass its own.
  final SessionService? sessionService;

  /// Opens the addresses and the phones of the foot; a test may pass its
  /// own. Without it the frame creates one.
  final UrlOpenerService? urlOpenerService;

  /// Brings the legal texts of the foot; a test may pass its own. Without
  /// it the sheet that shows one creates it.
  final UserService? userService;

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

  /// Opens [legalText] over the page.
  void _openLegalText(LegalText legalText) {
    LegalTextSheet.show(context, legalText, userService: widget.userService);
  }

  @override
  Widget build(BuildContext context) {
    final bottomBar = widget.bottomBar;

    return Scaffold(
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
                showsNavigation: widget.showsNavigation,
                adminSection: widget.adminSection,
                categories: widget.categories,
                onCategorySelected: widget.onCategorySelected,
              ),
            ),
            Expanded(
              child: CustomScrollView(
                // The bar goes over the page, which comes before it.
                paintOrder: SliverPaintOrder.lastIsTop,
                slivers: [
                  ...widget.slivers,
                  if (bottomBar != null) _SliverBottomBar(child: bottomBar),
                  // Takes the height the page leaves free, so the foot
                  // rests on the bottom of the window under a short page.
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AppFooter(
                        onOpenEmail: _openEmail,
                        onOpenPhone: _openPhone,
                        onOpenLegalText: _openLegalText,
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

/// Keeps its child at the bottom of the window until the scroll reaches the
/// place the child has in the page, between the content and the foot. From
/// there on the child scrolls with the page.
///
/// The child has a place of its own, so at the end of the page it covers
/// neither the last line of the content nor the foot.
class _SliverBottomBar extends SingleChildRenderObjectWidget {
  const _SliverBottomBar({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliverBottomBar();
}

class _RenderSliverBottomBar extends RenderSliverSingleBoxAdapter {
  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      geometry = SliverGeometry.zero;
      return;
    }
    child.layout(constraints.asBoxConstraints(), parentUsesSize: true);

    final extent = child.size.height;
    // What is left of the bar once it scrolls away with the foot.
    final paintExtent = math.max(0.0, extent - constraints.scrollOffset);
    // What the window shows from the place of the bar down: nothing while
    // that place is further down the page.
    final room = constraints.remainingPaintExtent;

    geometry = SliverGeometry(
      scrollExtent: extent,
      maxPaintExtent: extent,
      paintExtent: paintExtent,
      layoutExtent: math.min(paintExtent, room),
      // The bar goes up by what does not fit under its place.
      paintOrigin: math.min(0, room - paintExtent),
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: extent),
      hasVisualOverflow: true,
    );
    setChildParentData(child, constraints, geometry!);
  }

  /// Where the bar is painted, and not where its place is: otherwise moving
  /// the focus to the button, which is in view, would scroll the page to
  /// its end.
  @override
  double childScrollOffset(RenderBox child) {
    final windowEnd =
        (parent! as RenderViewportBase).offset.pixels +
        constraints.viewportMainAxisExtent;
    final placeEnd = constraints.precedingScrollExtent + child.size.height;
    return math.min(0, windowEnd - placeEnd);
  }
}
