import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

class HomeEmptyResults extends StatelessWidget {
  final VoidCallback onReset;

  const HomeEmptyResults({super.key, required this.onReset});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.search_off_rounded, size: 72.sp, color: colors.primary.withValues(alpha: 0.6)),
        SizedBox(height: 22.h),
        Text(
          'home_empty_title'.tr(),
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17.sp, color: colors.textPrimary),
        ),
        SizedBox(height: 7.h),
        Text(
          'home_empty_body'.tr(),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, height: 1.8, color: colors.textSecondary),
        ),
        SizedBox(height: 22.h),
        OutlinedButton(
          onPressed: onReset,
          child: Text(
            'home_reset_filters'.tr(),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
          ),
        ),
      ],
    );
  }
}
