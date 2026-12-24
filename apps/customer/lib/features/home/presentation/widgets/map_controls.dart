import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

import 'glass_panel.dart';

class _PanelButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color? color;

  const _PanelButton({required this.icon, required this.tooltip, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.colors.textPrimary;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 44.r,
          height: 43.r,
          child: Icon(icon, size: 19.sp, color: onTap == null ? ink.withValues(alpha: 0.35) : ink),
        ),
      ),
    );
  }
}

/// تقريب/تبعيد وإعادة التمركز على موقع المستخدم.
class MapControls extends StatelessWidget {
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback onRecenter;
  final bool hasLocation;

  const MapControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onRecenter,
    required this.hasLocation,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassPanel(
          child: Column(
            children: [
              _PanelButton(icon: Icons.add, tooltip: 'home_zoom_in'.tr(), onTap: onZoomIn),
              SizedBox(width: 44.r, child: const Divider(height: 1)),
              _PanelButton(icon: Icons.remove, tooltip: 'home_zoom_out'.tr(), onTap: onZoomOut),
            ],
          ),
        ),
        SizedBox(height: 9.h),
        GlassPanel(
          child: _PanelButton(
            icon: Icons.my_location,
            tooltip: 'home_recenter'.tr(),
            onTap: onRecenter,
            color: hasLocation ? colors.primary : colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// ⚠️ إضافة غير موجودة بالتصميم: بدونها لا طريق من الرئيسية إلى المفضلة
/// وحجوزاتي.
class HomeShortcuts extends StatelessWidget {
  final VoidCallback onFavorites;
  final VoidCallback onBookings;

  const HomeShortcuts({super.key, required this.onFavorites, required this.onBookings});

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PanelButton(
            icon: Icons.favorite_border,
            tooltip: 'favorites_title'.tr(),
            onTap: onFavorites,
          ),
          SizedBox(width: 44.r, child: const Divider(height: 1)),
          _PanelButton(
            icon: Icons.event_note_outlined,
            tooltip: 'my_bookings_title'.tr(),
            onTap: onBookings,
          ),
        ],
      ),
    );
  }
}

/// زر التبديل بين الخريطة والقائمة مع عدد النتائج.
class ViewToggleButton extends StatelessWidget {
  final bool isMap;
  final int resultCount;
  final VoidCallback onTap;

  const ViewToggleButton({
    super.key,
    required this.isMap,
    required this.resultCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.primary,
      shape: const StadiumBorder(),
      elevation: 6,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 13.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isMap ? Icons.list : Icons.map_outlined, size: 19.sp, color: colors.background),
              SizedBox(width: 9.w),
              Text(
                (isMap ? 'home_toggle_list' : 'home_toggle_map').tr(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                  color: colors.background,
                ),
              ),
              SizedBox(width: 9.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: colors.background.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  '$resultCount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11.sp,
                    color: colors.background,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
