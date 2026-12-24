import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

/// نافذة تمهيدية قبل نافذة إذن النظام.
class LocationPromptOverlay extends StatelessWidget {
  final VoidCallback onAllow;
  final VoidCallback onLater;

  const LocationPromptOverlay({super.key, required this.onAllow, required this.onLater});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ColoredBox(
      color: colors.textPrimary.withValues(alpha: 0.5),
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(26.r),
          child: Material(
            color: colors.background,
            borderRadius: BorderRadius.circular(24.r),
            child: Padding(
              padding: EdgeInsets.fromLTRB(24.w, 26.h, 24.w, 22.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 70.r,
                    height: 70.r,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.location_on_outlined, size: 34.sp, color: colors.primary),
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    'location_prompt_title'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17.5.sp,
                      height: 1.5,
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'location_prompt_body'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5.sp, height: 1.8, color: colors.textSecondary),
                  ),
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onAllow,
                      child: Text(
                        'location_prompt_allow'.tr(),
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextButton(
                    onPressed: onLater,
                    child: Text(
                      'location_prompt_later'.tr(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5.sp,
                        color: colors.textSecondary,
                      ),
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
