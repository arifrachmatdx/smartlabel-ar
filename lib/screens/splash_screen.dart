import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/l10n/app_text.dart';
import '../widgets/app_logo.dart';
import 'main_shell.dart';

/// Splash screen — satu-satunya tempat logo institusi ditampilkan.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _floatController;
  late final AnimationController _pulseController;
  late final List<_FloatingDot> _dots;

  @override
  void initState() {
    super.initState();
    final random = math.Random(11);
    _dots = List.generate(
      12,
      (i) => _FloatingDot(
        xFactor: random.nextDouble(),
        yFactor: random.nextDouble(),
        size: 4 + random.nextDouble() * 6,
        phase: random.nextDouble() * math.pi * 2,
      ),
    );

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    Timer(const Duration(milliseconds: 2800), _goToHome);
  }

  void _goToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainShell(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _entryController.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Animation<double> _interval(double start, double end) {
    return CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryLight,
                  AppColors.primary,
                  AppColors.logoBar,
                ],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, _) => CustomPaint(
              painter: _FloatingDotsPainter(
                dots: _dots,
                progress: _floatController.value,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  _AnimatedLogos(entry: _entryController),
                  const SizedBox(height: AppSpacing.xl),
                  FadeTransition(
                    opacity: _interval(0.45, 0.75),
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.12),
                        end: Offset.zero,
                      ).animate(_interval(0.45, 0.75)),
                      child: Column(
                        children: [
                          Text(
                            AppText.of(context).appName,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            AppText.of(context).appTagline,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _interval(0.65, 0.95),
                    child: Column(
                      children: [
                        ScaleTransition(
                          scale: Tween<double>(begin: 0.92, end: 1.08).animate(
                            CurvedAnimation(
                              parent: _pulseController,
                              curve: Curves.easeInOut,
                            ),
                          ),
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Icon(
                              Icons.document_scanner_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: 120,
                          child: LinearProgressIndicator(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.15),
                            color: AppColors.accent,
                            minHeight: 3,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          AppText.of(context).loadingApp,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedLogos extends StatelessWidget {
  const _AnimatedLogos({required this.entry});

  final AnimationController entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StaggeredLogo(
                index: i,
                entry: entry,
                assetPath: switch (i) {
                  0 => AppAssets.logoIwu,
                  1 => AppAssets.logoUnikom,
                  _ => AppAssets.logoDp3akb,
                },
                label: switch (i) {
                  0 => 'Logo IWU',
                  1 => 'Logo UNIKOM',
                  _ => 'Logo DP3AKB',
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StaggeredLogo extends StatelessWidget {
  const _StaggeredLogo({
    required this.index,
    required this.entry,
    required this.assetPath,
    required this.label,
  });

  final int index;
  final AnimationController entry;
  final String assetPath;
  final String label;

  @override
  Widget build(BuildContext context) {
    final start = 0.08 + (index * 0.12);
    final end = start + 0.35;
    final animation = CurvedAnimation(
      parent: entry,
      curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOutBack),
    );

    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.7, end: 1).animate(animation),
        child: AppLogo(
          label: label,
          assetPath: assetPath,
          size: 72,
        ),
      ),
    );
  }
}

class _FloatingDot {
  const _FloatingDot({
    required this.xFactor,
    required this.yFactor,
    required this.size,
    required this.phase,
  });

  final double xFactor;
  final double yFactor;
  final double size;
  final double phase;
}

class _FloatingDotsPainter extends CustomPainter {
  _FloatingDotsPainter({required this.dots, required this.progress});

  final List<_FloatingDot> dots;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final dot in dots) {
      final wave = math.sin((progress * math.pi * 2) + dot.phase);
      final x = dot.xFactor * size.width + wave * 12;
      final y = dot.yFactor * size.height +
          math.cos(progress * math.pi * 2 + dot.phase) * 10;
      final paint = Paint()
        ..color = Colors.white.withValues(
          alpha: (0.08 + (0.12 * (0.5 + 0.5 * wave))).clamp(0.0, 1.0),
        );
      canvas.drawCircle(Offset(x, y), dot.size / 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingDotsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
