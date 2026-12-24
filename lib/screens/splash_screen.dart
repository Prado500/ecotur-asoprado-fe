import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import 'auth_screen.dart';

/// First screen of the client: shows the brand while a fixed animation runs
/// and then moves on to the sign-in.
///
/// It asks the API for nothing, so it has no empty or error state.
class SplashScreen extends StatefulWidget {
  /// Creates the welcome screen.
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _totalDuration = Duration(milliseconds: 3800);

  /// Drives the progress bar from empty to full.
  late final AnimationController _progressController;

  /// Drives the endless orbit of the plane around the ring.
  late final AnimationController _orbitController;

  bool _reduceMotion = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _progressController = AnimationController(
      vsync: this,
      duration: _totalDuration,
    )..addStatusListener(_onProgressStatusChanged);

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    _reduceMotion = MediaQuery.of(context).disableAnimations;
    _progressController.forward();
    if (!_reduceMotion) {
      _orbitController.repeat();
    }
  }

  void _onProgressStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _goToLogin();
    }
  }

  void _goToLogin() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          // The same centred block on a phone and on a desktop. It scrolls
          // only if the window is too short to hold it.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _OrbitingBrand(
                  orbitController: _orbitController,
                  reduceMotion: _reduceMotion,
                ),
                const SizedBox(height: AppSpacing.xxl),
                const Text(
                  'ECOTUR ASOPRADO',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Explorando Prado-Tolima,\nun sendero a la vez',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.section),
                _ProgressSection(controller: _progressController),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The whole logotype inside the dashed ring, with the plane orbiting it.
class _OrbitingBrand extends StatelessWidget {
  final AnimationController orbitController;
  final bool reduceMotion;

  const _OrbitingBrand({
    required this.orbitController,
    required this.reduceMotion,
  });

  /// Box the logotype is fitted into without being cropped.
  static const double _logoWidth = 200;
  static const double _logoHeight = 120;

  /// Wide enough for the corners of the logotype box to stay inside the ring.
  static const double _ringDiameter = 248;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _ringDiameter,
      height: _ringDiameter,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Image.asset(
            'assets/images/asoprado_logo.jpeg',
            width: _logoWidth,
            height: _logoHeight,
            fit: BoxFit.contain,
          ),

          // Dashed flight path.
          const CustomPaint(
            size: Size(_ringDiameter, _ringDiameter),
            painter: _DashedRingPainter(color: AppColors.line),
          ),

          // With reduced motion the plane stays still at the top.
          reduceMotion
              ? const _OrbitPlane(angle: 0)
              : AnimatedBuilder(
                  animation: orbitController,
                  builder: (context, child) =>
                      _OrbitPlane(angle: orbitController.value * 2 * math.pi),
                ),
        ],
      ),
    );
  }
}

/// Places the plane on the ring at [angle] and turns it so that it always
/// faces the way it travels.
class _OrbitPlane extends StatelessWidget {
  final double angle;

  const _OrbitPlane({required this.angle});

  @override
  Widget build(BuildContext context) {
    const radius = _OrbitingBrand._ringDiameter / 2;
    final dx = radius * math.cos(angle - math.pi / 2);
    final dy = radius * math.sin(angle - math.pi / 2);

    return Transform.translate(
      offset: Offset(dx, dy),
      // The white disc hides the dashes of the ring behind the plane.
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          child: Transform.rotate(
            angle: angle + math.pi / 2,
            child: const Icon(
              Icons.flight_outlined,
              color: AppColors.forest,
              size: AppSizes.icon,
            ),
          ),
        ),
      ),
    );
  }
}

/// The progress bar and, below it, the text that says the client is loading.
///
/// It shows no percentage: the bar follows a fixed animation, not a real
/// download, and a number would claim a precision the client does not have.
class _ProgressSection extends StatelessWidget {
  final AnimationController controller;

  const _ProgressSection({required this.controller});

  static const double _barWidth = 140;
  static const double _barHeight = 6;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: _barWidth,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) => LinearProgressIndicator(
              value: controller.value,
              minHeight: _barHeight,
              borderRadius: AppRadii.pill,
              color: AppColors.forest,
              backgroundColor: AppColors.line,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Cargando…',
          style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}

/// Dashed ring: the flight path the plane orbits on.
class _DashedRingPainter extends CustomPainter {
  final Color color;

  const _DashedRingPainter({required this.color});

  static const double _strokeWidth = 2;
  static const int _dashCount = 36;

  /// Share of each segment that is drawn; the rest is the gap.
  static const double _dashFraction = 0.55;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);
    const dashSweep = (2 * math.pi) / _dashCount;

    for (int i = 0; i < _dashCount; i++) {
      final start = i * dashSweep;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        dashSweep * _dashFraction,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
