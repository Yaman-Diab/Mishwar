import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../../../core/widgets/verified_seal.dart';
import '../../domain/entities/home_farm.dart';

/// دبوس السعر لمزرعة واحدة.
class PricePin extends StatelessWidget {
  final HomeFarm farm;
  final bool selected;
  final VoidCallback onTap;

  const PricePin({super.key, required this.farm, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final filled = selected || farm.isVerified;
    final background = selected ? colors.accent : (filled ? colors.primary : colors.surface);
    final ring = filled ? colors.background : colors.primary;
    final ink = filled ? colors.background : colors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (farm.highDemand && !selected)
            Container(
              margin: EdgeInsets.only(bottom: 3.h),
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: colors.background, width: 1.5),
              ),
              child: Text(
                'home_high_demand'.tr(),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 8.5.sp,
                  color: colors.surface,
                ),
              ),
            ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: ring, width: 2),
              boxShadow: [
                BoxShadow(
                  color: colors.textPrimary.withValues(alpha: 0.28),
                  blurRadius: 10.r,
                  offset: Offset(0, 3.h),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (farm.isVerified) ...[
                  VerifiedSeal(
                    size: 16.r,
                    background: colors.background,
                    foreground: selected ? colors.accent : colors.primary,
                  ),
                  SizedBox(width: 5.w),
                ],
                Text(
                  'home_price_thousands'.tr(
                    namedArgs: {'value': '${(farm.pricePerDay / 1000).round()}'},
                  ),
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5.sp, color: ink),
                ),
              ],
            ),
          ),
          Container(width: 2, height: 9.h, color: ring),
        ],
      ),
    );
  }
}

/// فقاعة تجميع مزارع منطقة واحدة عند الزوم البعيد.
class ClusterBubble extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const ClusterBubble({super.key, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.accent,
          border: Border.all(color: colors.background, width: 3),
          boxShadow: [
            BoxShadow(
              color: colors.accent.withValues(alpha: 0.4),
              blurRadius: 14.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Text(
          '+$count',
          textDirection: ui.TextDirection.ltr,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.sp, color: colors.surface),
        ),
      ),
    );
  }
}

/// نقطة موقع المستخدم بنبضة متكررة.
class UserDot extends StatefulWidget {
  const UserDot({super.key});

  @override
  State<UserDot> createState() => _UserDotState();
}

class _UserDotState extends State<UserDot> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) => Container(
            width: (30 + 20 * _pulse.value).r,
            height: (30 + 20 * _pulse.value).r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary.withValues(alpha: 0.3 * (1 - _pulse.value)),
            ),
          ),
        ),
        Container(
          width: 18.r,
          height: 18.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primary,
            border: Border.all(color: colors.background, width: 3),
          ),
        ),
      ],
    );
  }
}
