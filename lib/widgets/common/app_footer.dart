import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/responsive_helper.dart';
import '../../view_models/legal_text_viewmodel.dart';
import 'app_link.dart';
import 'app_logo.dart';

/// The foot of every page of the frame, over the dark green: the logo on
/// its plate, how to reach ASOPRADO and, under them, the two legal texts and
/// what the client is.
///
/// From 900 px it reads from left to right: the logo, the contact data
/// without a name (two phones, an address and an e-mail address say what
/// they are) and the two lines that do need one, the opening hours and
/// where to complain. Below 900 px the same blocks go one under another,
/// in that order, centred.
///
/// The data are written as ASOPRADO gives them. The two e-mail addresses
/// and each of the two phones are links: the first open the mail program
/// and the others the dialer. The street address and the opening hours are
/// plain text. The two legal texts are links too. The foot opens nothing
/// itself: it tells the frame which address, phone or text was tapped
/// ([onOpenEmail], [onOpenPhone], [onOpenLegalText]).
///
/// Nothing here can be selected. A selectable region around the data threw
/// when a page was first mounted under another one, as the cover is when a
/// package is opened by its address.
class AppFooter extends StatelessWidget {
  /// Creates the foot, which hands a tapped address to [onOpenEmail], a
  /// tapped phone to [onOpenPhone] and a tapped text to [onOpenLegalText].
  const AppFooter({
    super.key,
    required this.onOpenEmail,
    required this.onOpenPhone,
    required this.onOpenLegalText,
  });

  /// Called with the e-mail address that was tapped, as it is shown.
  final ValueChanged<String> onOpenEmail;

  /// Called with the phone that was tapped, as it is shown.
  final ValueChanged<String> onOpenPhone;

  /// Called with the legal text whose name was tapped.
  final ValueChanged<LegalText> onOpenLegalText;

  /// The address ASOPRADO reads its mail at. It is written here and nowhere
  /// else: whatever else shows it reads it from here.
  static const String contactEmail = 'asoprado2008@yahoo.es';

  static const double _logoHeight = 64;

  static const String _firstPhone = '318 390 25 25';
  static const String _secondPhone = '318 415 20 37';
  static const String _address = 'Km 1 vía Prado - Purificación';
  static const String _openingHours = '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm';
  static const String _complaintsEmail =
      'atencionalciudadanoasoprado@gmail.com';
  static const String _tagline =
      'Paquetes turísticos de ASOPRADO en Prado, Tolima.';

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveHelper.isDesktop(context);
    final margin = ResponsiveHelper.isMobile(context)
        ? AppSpacing.md
        : AppSpacing.xl;

    // The content keeps the margin of a page and never gets wider than a
    // page, as a space on each side worked out from the width of the
    // window. The frame asks the foot how tall it is at the width of the
    // window before it lays it out: a space on each side is taken off in
    // that question too, where a box that only caps the width is not, so
    // the lines break at the same words both times. Otherwise, with large
    // text on a wide window, the foot was painted taller than the room it
    // had been given.
    final sideSpace = math.max(
      margin,
      (MediaQuery.sizeOf(context).width - AppSizes.contentMaxWidth) / 2,
    );

    // A link is 48 px high around its text: that is all the air the lines
    // of the contact need between them.
    final contact = _FootColumn(
      isCentred: !isWide,
      spacing: 0,
      children: [
        _PhonesLine(
          phones: const [_firstPhone, _secondPhone],
          isCentred: !isWide,
          onOpenPhone: onOpenPhone,
        ),
        _FootLine(value: _address, isCentred: !isWide),
        _FootLine(
          value: contactEmail,
          isCentred: !isWide,
          onTap: () => onOpenEmail(contactEmail),
        ),
      ],
    );
    final service = _FootColumn(
      isCentred: !isWide,
      spacing: AppSpacing.sm,
      children: [
        _FootLine(name: 'Atención', value: _openingHours, isCentred: !isWide),
        _FootLine(
          name: 'Quejas y reclamos',
          value: _complaintsEmail,
          isCentred: !isWide,
          onTap: () => onOpenEmail(_complaintsEmail),
        ),
      ],
    );

    // A Material, and not a box of colour, so the links have where to paint
    // the tone they take under the pointer and with the focus: over a plain
    // box that tone would be painted behind the green.
    return Material(
      color: AppColors.forest,
      // The green reaches the bottom edge of the window; only the content
      // keeps clear of the system bar of a phone.
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sideSpace,
            vertical: AppSpacing.xxl,
          ),
          // The foot takes the whole width whatever its content measures.
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isWide)
                  // The logo keeps its size; the two columns share what it
                  // leaves, and their text wraps before it leaves the row.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.section,
                    children: [
                      const AppLogo(height: _logoHeight),
                      Flexible(child: contact),
                      Flexible(child: service),
                    ],
                  )
                else ...[
                  const AppLogo(height: _logoHeight),
                  const SizedBox(height: AppSpacing.xl),
                  contact,
                  const SizedBox(height: AppSpacing.lg),
                  service,
                ],
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xl,
                  children: [
                    for (final legalText in LegalText.values)
                      AppLink.onForest(
                        key: Key('foot_${legalText.name}'),
                        label: legalText.title,
                        onTap: () => onOpenLegalText(legalText),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _tagline,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.onForestMuted,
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

/// Some lines of the foot, one under another: from their left edge beside
/// the logo, or centred when the foot is a single column.
class _FootColumn extends StatelessWidget {
  const _FootColumn({
    required this.isCentred,
    required this.spacing,
    required this.children,
  });

  final bool isCentred;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isCentred
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: spacing,
      children: children,
    );
  }
}

/// The two phones in one line, as ASOPRADO writes them: each one is a link
/// and the dash between them is text. When the line does not fit, the
/// second phone goes on to the next one.
class _PhonesLine extends StatelessWidget {
  const _PhonesLine({
    required this.phones,
    required this.isCentred,
    required this.onOpenPhone,
  });

  final List<String> phones;
  final bool isCentred;
  final ValueChanged<String> onOpenPhone;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: isCentred ? WrapAlignment.center : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xxs,
      children: [
        for (final (index, phone) in phones.indexed) ...[
          if (index > 0)
            Text(
              '-',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.onForest,
              ),
            ),
          AppLink.onForest(label: phone, onTap: () => onOpenPhone(phone)),
        ],
      ],
    );
  }
}

/// One way to reach ASOPRADO: its value and, over it, what it is when the
/// value does not say so by itself. With [onTap] the value is a link.
class _FootLine extends StatelessWidget {
  const _FootLine({
    required this.value,
    required this.isCentred,
    this.name,
    this.onTap,
  });

  final String? name;
  final String value;
  final bool isCentred;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final name = this.name;
    final onTap = this.onTap;
    final textAlign = isCentred ? TextAlign.center : TextAlign.start;
    final Widget text = onTap != null
        ? AppLink.onForest(label: value, onTap: onTap)
        : Text(
            value,
            textAlign: textAlign,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.onForest),
          );
    if (name == null) return text;

    return _FootColumn(
      isCentred: isCentred,
      spacing: 0,
      children: [
        Text(
          name,
          textAlign: textAlign,
          style: AppTextStyles.label.copyWith(color: AppColors.onForestMuted),
        ),
        text,
      ],
    );
  }
}
