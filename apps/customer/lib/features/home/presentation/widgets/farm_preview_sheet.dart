import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

/// لوحة سفلية غير حاجبة تظهر عند الضغط على دبوس.
class FarmPreviewSheet extends StatelessWidget {
  final VoidCallback onClose;
  final Widget child;

  const FarmPreviewSheet({super.key, required this.onClose, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.background,
      elevation: 12,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 34.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: colors.border,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    PositionedDirectional(
                      end: 0,
                      child: IconButton(
                        onPressed: onClose,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.close, size: 17.sp, color: colors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
