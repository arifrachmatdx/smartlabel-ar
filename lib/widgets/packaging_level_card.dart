import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/models/packaging_level.dart';

/// Kartu level kemasan dengan animasi bintang dan progress.
class PackagingLevelCard extends StatefulWidget {
  const PackagingLevelCard({
    super.key,
    required this.foundCount,
    this.totalCount = 8,
  });

  final int foundCount;
  final int totalCount;

  @override
  State<PackagingLevelCard> createState() => _PackagingLevelCardState();
}

class _PackagingLevelCardState extends State<PackagingLevelCard>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _entryController;
  late final List<_Sparkle> _sparkles;

  @override
  void initState() {
    super.initState();
    final random = math.Random(7);
    _sparkles = List.generate(
      10,
      (i) => _Sparkle(
        xFactor: random.nextDouble(),
        yFactor: random.nextDouble(),
        size: 5 + random.nextDouble() * 6,
        phase: random.nextDouble() * math.pi * 2,
        speed: 0.6 + random.nextDouble() * 0.8,
      ),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _floatController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = PackagingLevel.fromCounts(
      foundCount: widget.foundCount,
      totalCount: widget.totalCount,
    );

    return AnimatedBuilder(
      animation: _entryController,
      builder: (context, child) {
        final entry = Curves.easeOutCubic.transform(_entryController.value);
        return Transform.scale(
          scale: 0.96 + (0.04 * entry),
          child: Opacity(opacity: entry.clamp(0.0, 1.0), child: child),
        );
      },
      child: Material(
        elevation: 3,
        shadowColor: AppColors.primary.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryDark,
                      AppColors.primary,
                      AppColors.primaryLight,
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _floatController,
                builder: (context, _) => CustomPaint(
                  painter: _SparklePainter(
                    sparkles: _sparkles,
                    progress: _floatController.value,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.kelengkapanLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Level ${level.level}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        ' / 5',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: _FractionalStarRating(
                      rating: level.starRating,
                      entry: _entryController,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      _ratingLabel(level.starRating),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.accentMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    level.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    level.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.95),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    child: LinearProgressIndicator(
                      value: (level.percentage / 100).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.black.withValues(alpha: 0.2),
                      color: AppColors.accentLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${level.foundCount} dari ${level.totalCount} informasi ditemukan',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _ratingLabel(double rating) {
    final rounded = (rating * 10).round() / 10;
    return '$rounded / 5 bintang';
  }
}

/// Rating bintang 5 dengan isian proporsional persentase.
class _FractionalStarRating extends StatelessWidget {
  const _FractionalStarRating({
    required this.rating,
    required this.entry,
  });

  final double rating;
  final AnimationController entry;

  static const _starSize = 36.0;
  static const _filledColor = AppColors.accentLight;
  static const _emptyColor = Color(0x66FFFFFF);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final fill = (rating - index).clamp(0.0, 1.0);
        final delay = index * 0.1;
        final t = ((entry.value - delay) / (1 - delay)).clamp(0.0, 1.0);
        final scale = Curves.elasticOut.transform(t);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Transform.scale(
            scale: 0.85 + (0.15 * scale),
            child: SizedBox(
              width: _starSize,
              height: _starSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: _starSize,
                    color: _emptyColor,
                  ),
                  if (fill > 0)
                    ClipRect(
                      clipper: _HorizontalClipper(fill),
                      child: Icon(
                        Icons.star_rounded,
                        size: _starSize,
                        color: _filledColor,
                        shadows: [
                          Shadow(
                            color: AppColors.accent.withValues(alpha: 0.6),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _HorizontalClipper extends CustomClipper<Rect> {
  _HorizontalClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * fraction, size.height);
  }

  @override
  bool shouldReclip(covariant _HorizontalClipper oldClipper) {
    return oldClipper.fraction != fraction;
  }
}

class _Sparkle {
  const _Sparkle({
    required this.xFactor,
    required this.yFactor,
    required this.size,
    required this.phase,
    required this.speed,
  });

  final double xFactor;
  final double yFactor;
  final double size;
  final double phase;
  final double speed;
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.sparkles, required this.progress});

  final List<_Sparkle> sparkles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final sparkle in sparkles) {
      final wave =
          math.sin((progress * math.pi * 2 * sparkle.speed) + sparkle.phase);
      final x = sparkle.xFactor * size.width + wave * 8;
      final y = sparkle.yFactor * size.height +
          math.cos(progress * math.pi * 2 + sparkle.phase) * 6;
      final opacity = (0.12 + (0.28 * (0.5 + 0.5 * wave))).clamp(0.0, 1.0);

      final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), sparkle.size / 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
