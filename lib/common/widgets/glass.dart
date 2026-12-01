import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Frosted "liquid glass" surface in the style of iOS 26: blurs what is
/// behind it, with a soft top highlight and a hairline rim.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(32)),
    this.padding = EdgeInsets.zero,
    this.shape = BoxShape.rectangle,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsets padding;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = shape == BoxShape.circle ? null : borderRadius;

    final decoration = BoxDecoration(
      shape: shape,
      borderRadius: radius,
      border: Border.all(color: p.glassBorder, width: 0.8),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.alphaBlend(
            Colors.white.withValues(alpha: dark ? 0.06 : 0.35),
            p.glassTint,
          ),
          p.glassTint,
        ],
      ),
    );

    final clipped = shape == BoxShape.circle
        ? ClipOval(child: _blur(decoration))
        : ClipRRect(borderRadius: borderRadius, child: _blur(decoration));

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.45 : 0.12),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: clipped,
    );
  }

  Widget _blur(BoxDecoration decoration) => BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
    child: DecoratedBox(
      decoration: decoration,
      child: Padding(padding: padding, child: child),
    ),
  );
}
