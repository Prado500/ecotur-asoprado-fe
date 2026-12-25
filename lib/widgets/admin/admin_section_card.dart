import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../common/app_card.dart';

/// One section of an administration form: a card with its title, a line and
/// the fields of the section below.
///
/// It is an [AppCard], so the two forms share the surface, the border and
/// the radius of every other card. The title wraps instead of overflowing on
/// a narrow phone.
class AdminSectionCard extends StatelessWidget {
  /// What the fields of the section have in common.
  final String title;

  /// The fields of the section.
  final Widget content;

  /// Creates a section with its [title] above its [content].
  const AdminSectionCard({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(header: true, child: Text(title, style: AppTextStyles.h3)),
          const Divider(height: AppSpacing.xxl),
          content,
        ],
      ),
    );
  }
}
