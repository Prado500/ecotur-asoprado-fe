import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../view_models/legal_text_viewmodel.dart';
import '../auth/terms_sheet.dart';
import 'app_error_state.dart';
import 'app_skeleton.dart';

/// The sheet of the sign-up with one of the two legal texts, for whoever
/// opens it from the foot of a page: the text is asked for when it opens, so
/// it also has a state while it arrives and one when it does not.
class LegalTextSheet extends StatefulWidget {
  /// Creates the sheet of [legalText]; a test may pass its own service.
  const LegalTextSheet({super.key, required this.legalText, this.userService});

  /// Which of the two texts it shows.
  final LegalText legalText;

  /// Brings the text; a test may pass its own.
  final UserService? userService;

  /// Opens the sheet of [legalText] over the current screen and completes
  /// when it closes.
  static Future<void> show(
    BuildContext context,
    LegalText legalText, {
    UserService? userService,
  }) => TermsSheet.open(
    context,
    (_) => LegalTextSheet(legalText: legalText, userService: userService),
  );

  @override
  State<LegalTextSheet> createState() => _LegalTextSheetState();
}

class _LegalTextSheetState extends State<LegalTextSheet> {
  /// Height of a placeholder: about the one of a paragraph.
  static const double _skeletonHeight = 72;

  late final LegalTextViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LegalTextViewModel(
      widget.userService ?? UserService(),
      widget.legalText,
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.legalText.title;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final text = _viewModel.text;
        final errorMessage = _viewModel.errorMessage;

        if (text != null) {
          return TermsSheet(
            key: const Key('legal_text'),
            title: title,
            text: text,
          );
        }
        return TermsSheet.withoutText(
          title: title,
          placeholder: errorMessage != null
              ? AppErrorState(
                  key: const Key('legal_text_error'),
                  message: errorMessage,
                  onRetry: _viewModel.load,
                )
              : const AppSkeletonList(
                  key: Key('legal_text_loading'),
                  itemHeight: _skeletonHeight,
                ),
        );
      },
    );
  }
}
