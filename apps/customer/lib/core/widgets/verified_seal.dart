import 'package:flutter/material.dart';
import 'package:mashwar_core/mashwar_core.dart';

/// قرص صغير بداخله ختم التوثيق — بكرت المزرعة ودبوس الخريطة.
class VerifiedSeal extends StatelessWidget {
  final double size;
  final Color background;
  final Color foreground;

  const VerifiedSeal({
    super.key,
    required this.size,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: CustomPaint(
        size: Size.square(size * 0.62),
        painter: SealMarkPainter(
          showRing: false,
          markColor: foreground,
          veinColor: background,
          armStrokeWidth: 13,
        ),
      ),
    );
  }
}
