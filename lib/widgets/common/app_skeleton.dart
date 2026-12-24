import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

/// Text a screen reader says in place of a loading placeholder.
const String _loadingLabel = 'Cargando';

/// A still grey block that holds the place of something that is loading.
///
/// It does not move on purpose: an endless animation says nothing new and
/// keeps a widget test from ever settling.
class AppSkeleton extends StatelessWidget {
  /// Height of the block.
  final double height;

  /// Width of the block; by default it fills the width it is given.
  final double width;

  /// Creates a placeholder of the given size.
  const AppSkeleton({
    super.key,
    required this.height,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _loadingLabel,
      child: SizedBox(
        height: height,
        width: width,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.skeleton,
            borderRadius: AppRadii.card,
          ),
        ),
      ),
    );
  }
}

/// Several placeholders one below the other, for a list that is loading.
///
/// A screen reader announces it once, not once per block. If the blocks do
/// not fit in the height it is given, the last ones are cut instead of
/// overflowing.
class AppSkeletonList extends StatelessWidget {
  /// Height of each block: the height of the row it stands for.
  final double itemHeight;

  /// How many blocks to paint.
  final int count;

  /// Creates [count] placeholders of [itemHeight] each.
  const AppSkeletonList({super.key, required this.itemHeight, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _loadingLabel,
      child: ExcludeSemantics(
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) => AppSkeleton(height: itemHeight),
        ),
      ),
    );
  }
}
