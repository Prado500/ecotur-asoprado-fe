import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/responsive_helper.dart';
import 'app_content.dart';
import 'app_logo.dart';

/// The foot of every page of the frame, centred over the dark green: the
/// logo on its plate, what the client is, and how to reach ASOPRADO.
///
/// The five contact lines are written as ASOPRADO gives them. They are
/// text that can be selected and copied, not links.
class AppFooter extends StatelessWidget {
  /// Creates the foot.
  const AppFooter({super.key});

  static const double _logoHeight = 40;

  /// How many contact lines share the first row on a desktop; the others
  /// share the second.
  static const int _firstRowCount = 3;

  /// What ASOPRADO gives to be reached: the name of each line and its
  /// value, letter by letter.
  static const List<(String, String)> _contact = [
    ('Dirección', 'Km 1 vía Prado - Purificación'),
    ('Correo electrónico', 'asoprado2008@yahoo.es'),
    ('Celular', '318 390 25 25 - 318 415 20 37'),
    ('Horario de atención', '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm'),
    ('Quejas y reclamos', 'atencionalciudadanoasoprado@gmail.com'),
  ];

  @override
  Widget build(BuildContext context) {
    final lines = [
      for (final (name, value) in _contact)
        _ContactLine(name: name, value: value),
    ];

    return ColoredBox(
      color: AppColors.forest,
      // The green reaches the bottom edge of the window; only the content
      // keeps clear of the system bar of a phone.
      child: SafeArea(
        top: false,
        child: AppContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(height: _logoHeight),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Paquetes turísticos de ASOPRADO en Prado, Tolima.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.onForestMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                // The selection of the theme is blue, which the dark green
                // hides: here it takes a colour that shows.
                DefaultSelectionStyle.merge(
                  selectionColor: AppColors.selectionOnForest,
                  child: SelectionArea(
                    // Below 900 px each line takes its own row; from there
                    // on they share two. The rows are written out, not left
                    // to wrap: the frame asks the foot for its height
                    // before giving it a width, and the two must agree.
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.lg,
                      children: ResponsiveHelper.isDesktop(context)
                          ? [
                              _ContactRow(lines.sublist(0, _firstRowCount)),
                              _ContactRow(lines.sublist(_firstRowCount)),
                            ]
                          : lines,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Some contact lines side by side, centred. Each takes the width of its
/// text; if they do not fit, they share the row and their text wraps.
class _ContactRow extends StatelessWidget {
  const _ContactRow(this.lines);

  final List<Widget> lines;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xxl,
      children: [for (final line in lines) Flexible(child: line)],
    );
  }
}

/// One way to reach ASOPRADO: what it is and, under it, its value.
class _ContactLine extends StatelessWidget {
  const _ContactLine({required this.name, required this.value});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          textAlign: TextAlign.center,
          style: AppTextStyles.label.copyWith(color: AppColors.onForestMuted),
        ),
        Text(
          value,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.onForest),
        ),
      ],
    );
  }
}
