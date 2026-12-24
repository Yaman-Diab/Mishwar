import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../domain/entities/farm_filters.dart';
import 'glass_panel.dart';

/// شريط البحث وزر الفلاتر وشرائح الفلترة السريعة.
class HomeSearchHeader extends StatefulWidget {
  final String query;
  final QuickChip? chip;
  final int activeFilters;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<QuickChip> onChipTap;
  final VoidCallback onOpenFilters;

  const HomeSearchHeader({
    super.key,
    required this.query,
    required this.chip,
    required this.activeFilters,
    required this.onQueryChanged,
    required this.onChipTap,
    required this.onOpenFilters,
  });

  @override
  State<HomeSearchHeader> createState() => _HomeSearchHeaderState();
}

class _HomeSearchHeaderState extends State<HomeSearchHeader> {
  late final TextEditingController _controller = TextEditingController(text: widget.query);

  @override
  void didUpdateWidget(HomeSearchHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    // التصفير من خارج الحقل (زر "صفّر الفلاتر").
    if (widget.query != _controller.text) _controller.text = widget.query;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            children: [
              Expanded(child: _buildSearchField(colors)),
              SizedBox(width: 9.w),
              _buildFilterButton(colors),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          height: 40.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 2.h),
            itemCount: QuickChip.values.length,
            separatorBuilder: (_, _) => SizedBox(width: 8.w),
            itemBuilder: (context, index) => _buildChip(colors, QuickChip.values[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField(AppSemanticColors colors) {
    return GlassPanel(
      child: SizedBox(
        height: 50.h,
        child: Row(
          children: [
            SizedBox(width: 14.w),
            Icon(Icons.search, size: 19.sp, color: colors.textSecondary),
            SizedBox(width: 9.w),
            Expanded(
              child: TextField(
                controller: _controller,
                onChanged: widget.onQueryChanged,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5.sp,
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration.collapsed(hintText: 'home_search_hint'.tr()).copyWith(
                  filled: false,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
            if (widget.query.isNotEmpty)
              IconButton(
                onPressed: () {
                  _controller.clear();
                  widget.onQueryChanged('');
                },
                icon: Icon(Icons.close, size: 16.sp, color: colors.textPrimary),
              )
            else
              SizedBox(width: 14.w),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(AppSemanticColors colors) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GlassPanel(
          child: InkWell(
            onTap: widget.onOpenFilters,
            child: SizedBox(
              width: 50.r,
              height: 50.h,
              child: Icon(Icons.tune, size: 20.sp, color: colors.textPrimary),
            ),
          ),
        ),
        if (widget.activeFilters > 0)
          PositionedDirectional(
            top: -3.h,
            end: -3.w,
            child: Container(
              constraints: BoxConstraints(minWidth: 19.r, minHeight: 19.r),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: colors.background, width: 2),
              ),
              child: Text(
                '${widget.activeFilters}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 9.5.sp,
                  color: colors.surface,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildChip(AppSemanticColors colors, QuickChip chip) {
    final selected = chip == widget.chip;

    return Material(
      color: selected ? colors.primary : colors.background.withValues(alpha: 0.92),
      shape: StadiumBorder(
        side: BorderSide(color: selected ? colors.primary : colors.border),
      ),
      elevation: 1,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => widget.onChipTap(chip),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Row(
            children: [
              if (selected) ...[
                Icon(Icons.check, size: 13.sp, color: colors.surface),
                SizedBox(width: 6.w),
              ],
              Text(
                'home_chip_${chip.name}'.tr(),
                style: TextStyle(
                  fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                  fontSize: 12.5.sp,
                  color: selected ? colors.surface : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
