import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// App mark: three rising bars (a company's results) inside a rounded tile.
/// [progress] 0..1 grows the bars, used by the splash animation.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 96, this.progress = 1});

  final double size;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.29),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: CustomPaint(painter: _BarsPainter(progress)),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final barW = w * 0.15;
    final gap = w * 0.07;
    final baseY = w * 0.74;
    final left = (w - barW * 3 - gap * 2) / 2;
    const heights = [0.22, 0.34, 0.48];

    for (var i = 0; i < 3; i++) {
      // Stagger each bar so they rise one after another.
      final t = Curves.easeOutCubic.transform(
        ((progress - i * 0.15) / 0.7).clamp(0.0, 1.0),
      );
      final h = w * heights[i] * t;
      final x = left + i * (barW + gap);
      final paint = Paint()
        ..color = i == 2
            ? AppColors.brand
            : AppColors.brand.withValues(alpha: 0.35 + i * 0.2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, baseY - h, barW, h),
          Radius.circular(barW * 0.35),
        ),
        paint,
      );
      if (i == 2 && t > 0.9) {
        canvas.drawCircle(
          Offset(x + barW / 2, baseY - h - w * 0.1),
          w * 0.045 * ((t - 0.9) / 0.1),
          Paint()..color = AppColors.mint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.progress != progress;
}
