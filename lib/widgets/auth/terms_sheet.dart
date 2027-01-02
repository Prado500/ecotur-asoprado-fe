import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// Sheet that shows one of the texts a sign-up accepts, the terms or the
/// data policy, as the API gave it. While there is no text, whoever opens it
/// says what goes in its place ([TermsSheet.withoutText]).
///
/// The text scrolls inside the sheet and the title stays in place with the
/// way to close it. Closing changes nothing: reading a text is not
/// accepting it, which is done with its checkbox in the form.
class TermsSheet extends StatelessWidget {
  /// What the text is, for the top of the sheet.
  final String title;

  /// The text: plain, with a blank line between paragraphs. `null` while
  /// there is none.
  final String? text;

  /// What the sheet shows while there is no [text].
  final Widget? placeholder;

  /// Creates the sheet for [text] under its [title].
  const TermsSheet({super.key, required this.title, required String this.text})
    : placeholder = null;

  /// Creates the sheet of a text that is not here, with [placeholder] in its
  /// place.
  const TermsSheet.withoutText({
    super.key,
    required this.title,
    required Widget this.placeholder,
  }) : text = null;

  /// Share of the window height the sheet may take, so the screen behind it
  /// still shows and a tap there closes it.
  static const double _maxHeightFraction = 0.85;

  static final _paragraphBreak = RegExp(r'\n\s*\n');

  /// Opens the sheet over the current screen and completes when it closes.
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String text,
  }) => open(context, (_) => TermsSheet(title: title, text: text));

  /// Opens what [builder] gives as [show] opens the sheet, for whoever has
  /// to change it while it is open.
  static Future<void> open(BuildContext context, WidgetBuilder builder) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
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
              child: placeholder ?? _buildText(text ?? ''),
            ),
          ),
        ],
      ),
    );
  }

  /// The paragraphs of [text], one under another.
  Widget _buildText(String text) {
    final paragraphs = text
        .split(_paragraphBreak)
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, paragraph) in paragraphs.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.md),
          Text(paragraph, style: AppTextStyles.body),
        ],
      ],
    );
  }
}
