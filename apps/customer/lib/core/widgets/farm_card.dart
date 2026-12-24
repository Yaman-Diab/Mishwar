import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

import 'verified_seal.dart';

/// كرت المزرعة المشترك: المفضلة، قائمة الرئيسية، ومعاينة دبوس الخريطة.
/// ودجت عرض فقط — المستدعي يجهّز الاسم والمنطقة والمسافة.
class FarmCard extends StatelessWidget {
  final String name;
  final String? region;
  final String? distance;
  final double? rating;
  final bool isVerified;
  final double pricePerDay;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final double? imageHeight;

  const FarmCard({
    super.key,
    required this.name,
    required this.region,
    required this.distance,
    required this.rating,
    required this.isVerified,
    required this.pricePerDay,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: colors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 14.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_buildImage(colors), _buildFooter(context, colors)],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(AppSemanticColors colors) {
    return SizedBox(
      height: imageHeight ?? 150.h,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ImagePlaceholder(label: ''),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.center,
                colors: [
                  colors.textPrimary.withValues(alpha: 0.65),
                  colors.textPrimary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          if (isVerified)
            PositionedDirectional(
              top: 11.h,
              start: 11.w,
              child: _GlassChip(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VerifiedSeal(size: 18.r, background: colors.primary, foreground: colors.background),
                    SizedBox(width: 6.w),
                    Text(
                      'farm_card_verified'.tr(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 10.5.sp,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          PositionedDirectional(
            top: 11.h,
            end: 11.w,
            child: InkWell(
              onTap: onToggleFavorite,
              customBorder: const CircleBorder(),
              child: Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.94),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? colors.accent : colors.textPrimary,
                  size: 19.sp,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: 11.h,
            start: 13.w,
            end: 13.w,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _buildTitle(colors)),
                if (rating != null) ...[
                  SizedBox(width: 8.w),
                  _GlassChip(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded, size: 12.sp, color: colors.accent),
                        SizedBox(width: 4.w),
                        Text(
                          rating!.toStringAsFixed(1),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 10.5.sp,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(AppSemanticColors colors) {
    final muted = colors.background.withValues(alpha: 0.85);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5.sp, color: colors.background),
        ),
        if (region != null || distance != null) ...[
          SizedBox(height: 4.h),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 12.sp, color: muted),
              SizedBox(width: 4.w),
              if (region != null)
                Flexible(
                  child: Text(
                    region!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 11.sp, color: muted),
                  ),
                ),
              if (region != null && distance != null)
                Container(
                  width: 3.r,
                  height: 3.r,
                  margin: EdgeInsets.symmetric(horizontal: 6.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.background.withValues(alpha: 0.5),
                  ),
                ),
              if (distance != null)
                Text(
                  distance!,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11.sp,
                    color: colors.background,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFooter(BuildContext context, AppSemanticColors colors) {
    return Padding(
      padding: EdgeInsets.fromLTRB(15.w, 12.h, 15.w, 13.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: PriceFormatter.syp(pricePerDay, localeCode: context.locale.languageCode),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                  color: colors.textPrimary,
                ),
                children: [
                  TextSpan(
                    text: ' ${'farm_card_per_day'.tr()}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 11.sp,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(
            'farm_card_view_details'.tr(),
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.sp, color: colors.primary),
          ),
          SizedBox(width: 4.w),
          // تنعكس تلقائياً بالاتجاه من اليمين لليسار.
          Icon(Icons.arrow_forward_ios, size: 11.sp, color: colors.primary),
        ],
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  final Widget child;

  const _GlassChip({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: context.colors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: child,
    );
  }
}
