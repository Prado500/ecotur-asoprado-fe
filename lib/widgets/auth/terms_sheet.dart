import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// Sheet that shows one of the texts a sign-up accepts, the terms or the
/// data policy, as the API gave it.
///
/// The text scrolls inside the sheet and the title stays in place with the
/// way to close it. Closing changes nothing: reading a text is not
/// accepting it, which is done with its checkbox in the form.
class TermsSheet extends StatelessWidget {
  /// What the text is, for the top of the sheet.
  final String title;

  /// The text: plain, with a blank line between paragraphs.
  final String text;

  /// Creates the sheet for [text] under its [title].
  const TermsSheet({super.key, required this.title, required this.text});

  /// Share of the window height the sheet may take, so the screen behind it
  /// still shows and a tap there closes it.
  static const double _maxHeightFraction = 0.85;

  static final _paragraphBreak = RegExp(r'\n\s*\n');

  /// Opens the sheet over the current screen and completes when it closes.
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String text,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => TermsSheet(title: title, text: text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paragraphs = text
        .split(_paragraphBreak)
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _maxHeightFraction,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(child: Text(title, style: AppTextStyles.h2)),
                IconButton(
                  tooltip: 'Cerrar',
                  icon: const Icon(Icons.close_outlined),
                  constraints: const BoxConstraints(
                    minWidth: AppSizes.touchTarget,
                    minHeight: AppSizes.touchTarget,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (index, paragraph) in paragraphs.indexed) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.md),
                    Text(paragraph, style: AppTextStyles.body),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
