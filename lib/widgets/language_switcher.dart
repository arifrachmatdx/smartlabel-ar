import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/l10n/locale_controller.dart';

/// Pilihan bahasa ringkas: bendera Indonesia dan Inggris di pojok kanan.
class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final code = LocaleController.instance.locale.languageCode;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FlagChoice(
              selected: code == 'id',
              label: 'ID',
              semanticsLabel: 'Indonesia',
              flag: const _Flag.indonesia(),
              onTap: () =>
                  LocaleController.instance.setLocale(const Locale('id')),
            ),
            _FlagChoice(
              selected: code == 'en',
              label: 'EN',
              semanticsLabel: 'English',
              flag: const _Flag.unitedKingdom(),
              onTap: () =>
                  LocaleController.instance.setLocale(const Locale('en')),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlagChoice extends StatelessWidget {
  const _FlagChoice({
    required this.selected,
    required this.label,
    required this.semanticsLabel,
    required this.flag,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final String semanticsLabel;
  final Widget flag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      child: Material(
        color: selected ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36, minWidth: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  flag,
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.primary
                              : AppColors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  const _Flag.indonesia() : unitedKingdom = false;

  const _Flag.unitedKingdom() : unitedKingdom = true;

  final bool unitedKingdom;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 18,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: const Color(0x33000000)),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: unitedKingdom
            ? const _UnionJackPainter()
            : const _IndonesiaPainter(),
      ),
    );
  }
}

class _IndonesiaPainter extends CustomPainter {
  const _IndonesiaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()..color = const Color(0xFFE31D1C);
    final white = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height / 2), red);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2),
      white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bendera Inggris yang tetap terbaca pada ukuran ikon.
class _UnionJackPainter extends CustomPainter {
  const _UnionJackPainter();

  static const _blue = Color(0xFF012169);
  static const _red = Color(0xFFC8102E);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = _blue);

    final whiteDiag = Paint()
      ..color = Colors.white
      ..strokeWidth = size.height * 0.34
      ..strokeCap = StrokeCap.square;
    final redDiag = Paint()
      ..color = _red
      ..strokeWidth = size.height * 0.12
      ..strokeCap = StrokeCap.square;

    canvas.drawLine(Offset.zero, Offset(size.width, size.height), whiteDiag);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), whiteDiag);
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), redDiag);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), redDiag);

    final whiteCross = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width,
        height: size.height * 0.38,
      ),
      whiteCross,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * 0.24,
        height: size.height,
      ),
      whiteCross,
    );

    final redCross = Paint()..color = _red;
    canvas.drawRect(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width,
        height: size.height * 0.2,
      ),
      redCross,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * 0.12,
        height: size.height,
      ),
      redCross,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
