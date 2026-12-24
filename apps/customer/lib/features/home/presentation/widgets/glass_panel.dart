import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

/// سطح شبه معتم فوق الخريطة (شريط البحث وأزرار التحكم).
class GlassPanel extends StatelessWidget {
  final Widget child;

  const GlassPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.background.withValues(alpha: 0.94),
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shadowColor: colors.textPrimary.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: colors.border),
      ),
      child: child,
    );
  }
}
