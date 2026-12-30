import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

/// Text a screen reader says in place of a loading placeholder.
const String _loadingLabel = 'Cargando';

/// A grey block that holds the place of something that is loading.
///
/// A shine crosses it from left to right, so the wait reads as work in
/// progress and not as an empty box. The shine passes a fixed number of
/// times and then the block rests: a load that takes longer ends with a
/// still block, and a widget test that waits for the page to settle still
/// finishes. The limit is the animation's own, not a timer.
///
/// When the system asks for less motion the block never moves.
class AppSkeleton extends StatefulWidget {
  /// Height of the block.
  final double height;

  /// Width of the block; by default it fills the width it is given.
  final double width;

  /// Corners of the block. A placeholder that fills a box whose shape is
  /// set by someone else (a photo inside a card) passes
  /// [BorderRadius.zero].
  final BorderRadius borderRadius;

  /// Creates a placeholder of the given size.
  const AppSkeleton({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.borderRadius = AppRadii.card,
  });

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  /// How many times the shine crosses the block before it rests.
  static const int _shinePasses = 4;

  /// How long the shine takes to cross the block once.
  static const Duration _shineDuration = Duration(milliseconds: 1500);

  /// Half the width of the shine, in the units of [Alignment]: the whole
  /// block is 2 wide, so the shine takes half of it.
  static const double _shineHalfWidth = 0.5;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _shineDuration,
  );

  /// Whether the shine was already started: it runs once in the life of
  /// the block, also if the block is rebuilt.
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      // A block that is not animating is painted still, wherever the
      // shine was.
      _controller.stop();
    } else if (!_hasStarted) {
      _hasStarted = true;
      _controller.repeat(count: _shinePasses);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The block with the shine where [progress] puts it: at 0 it is about to
  /// enter by the left edge, and at 1 it has just left by the right one.
  BoxDecoration _shineAt(double progress) {
    final travel = 2 * (1 + _shineHalfWidth);
    final center =
        -1 - _shineHalfWidth + Curves.easeInOut.transform(progress) * travel;

    return BoxDecoration(
      borderRadius: widget.borderRadius,
      gradient: LinearGradient(
        begin: Alignment(center - _shineHalfWidth, 0),
        end: Alignment(center + _shineHalfWidth, 0),
        colors: const [
          AppColors.skeleton,
          AppColors.skeletonShine,
          AppColors.skeleton,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _loadingLabel,
      child: SizedBox(
        height: widget.height,
        width: widget.width,
        // Only the block is painted again on each frame of the shine.
        child: RepaintBoundary(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => DecoratedBox(
              decoration: _controller.isAnimating
                  ? _shineAt(_controller.value)
                  : BoxDecoration(
                      color: AppColors.skeleton,
                      borderRadius: widget.borderRadius,
                    ),
            ),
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
