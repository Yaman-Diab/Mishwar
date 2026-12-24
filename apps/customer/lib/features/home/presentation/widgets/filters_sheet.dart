import 'package:dartz/dartz.dart' show some, none;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../../location/domain/services/region_catalog.dart';
import '../../../location/presentation/cubit/location_cubit.dart';
import '../../../location/presentation/cubit/location_state.dart';
import '../../../location/presentation/widgets/location_labels.dart';
import '../../domain/entities/farm_filters.dart';
import '../../domain/entities/home_farm.dart';
import '../../domain/services/date_ranges.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

/// يُغلق دون تطبيق = تُهمل التعديلات (يستدعي الفاتح `discardDraft`).
Future<void> showFiltersSheet(BuildContext context) async {
  final cubit = context.read<HomeCubit>()..openFilters();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
    ),
    builder: (_) => BlocProvider.value(value: cubit, child: const _FiltersSheet()),
  );
  if (!cubit.isClosed) cubit.discardDraft();
}

class _FiltersSheet extends StatelessWidget {
  const _FiltersSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cubit = context.read<HomeCubit>();

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final draft = state.draft ?? state.filters;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.87),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context, colors),
              Divider(height: 1, color: colors.border),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(22.w, 18.h, 22.w, 20.h),
                  children: [
                    _buildRegion(context, draft, cubit),
                    SizedBox(height: 22.h),
                    _buildPrice(context, draft, cubit),
                    SizedBox(height: 22.h),
                    _buildRadius(context, draft, cubit),
                    SizedBox(height: 22.h),
                    _buildDate(context, draft, cubit),
                    SizedBox(height: 22.h),
                    _buildGuests(context, draft, cubit),
                    SizedBox(height: 22.h),
                    _Section(
                      title: 'home_filters_occasion'.tr(),
                      child: _OptionWrap(
                        options: [
                          for (final occasion in OccasionType.values)
                            _Option(
                              label: 'occasion_${occasion.name}'.tr(),
                              selected: draft.occasion == occasion,
                              onTap: () => cubit.updateDraft(
                                draft.copyWith(
                                  occasion: draft.occasion == occasion ? none() : some(occasion),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: 22.h),
                    _Section(
                      title: 'home_filters_type'.tr(),
                      child: _OptionWrap(
                        options: [
                          for (final type in PropertyType.values)
                            _Option(
                              label: 'property_${type.name}'.tr(),
                              selected: draft.type == type,
                              onTap: () => cubit.updateDraft(
                                draft.copyWith(type: draft.type == type ? none() : some(type)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.border),
              Padding(
                padding: EdgeInsets.fromLTRB(22.w, 13.h, 22.w, 20.h),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      cubit.applyDraft();
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'home_filters_apply'.tr(),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5.sp),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AppSemanticColors colors) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22.w, 14.h, 14.w, 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'home_filters_title'.tr(),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17.sp,
              color: colors.textPrimary,
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<HomeCubit>().resetAll();
              Navigator.of(context).pop();
            },
            child: Text(
              'home_filters_reset_all'.tr(),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegion(BuildContext context, FarmFilters draft, HomeCubit cubit) {
    return _Section(
      title: 'home_filters_region'.tr(),
      child: _OptionWrap(
        options: [
          _Option(
            label: 'region_all'.tr(),
            selected: draft.region == null,
            onTap: () => cubit.updateDraft(draft.copyWith(region: none())),
          ),
          for (final region in RegionCatalog.regions)
            _Option(
              label: regionDisplayName(region),
              selected: draft.region == region,
              onTap: () => cubit.updateDraft(draft.copyWith(region: some(region))),
            ),
        ],
      ),
    );
  }

  Widget _buildPrice(BuildContext context, FarmFilters draft, HomeCubit cubit) {
    final localeCode = context.locale.languageCode;
    String thousands(double value) =>
        'price_thousand_label'.tr(namedArgs: {'value': '${(value / 1000).round()}'});

    return _Section(
      title: 'home_filters_price'.tr(),
      value: draft.hasPriceLimit
          ? 'home_filters_up_to'.tr(
              namedArgs: {'value': PriceFormatter.syp(draft.priceLimit, localeCode: localeCode)},
            )
          : 'home_filters_price_any'.tr(),
      child: Column(
        children: [
          Slider(
            min: FarmFilters.minPrice,
            max: FarmFilters.maxPrice,
            divisions: ((FarmFilters.maxPrice - FarmFilters.minPrice) / FarmFilters.priceStep)
                .round(),
            value: draft.priceLimit,
            onChanged: (value) => cubit.updateDraft(draft.copyWith(priceLimit: value)),
          ),
          _RangeEnds(min: thousands(FarmFilters.minPrice), max: thousands(FarmFilters.maxPrice)),
        ],
      ),
    );
  }

  Widget _buildRadius(BuildContext context, FarmFilters draft, HomeCubit cubit) {
    final colors = context.colors;
    final location = context.watchLocation();

    final hint = !location.isFromUser
        ? 'home_radius_hint_damascus'.tr()
        : location.placeName == null
        ? 'home_radius_hint_user'.tr()
        : 'home_radius_hint_near'.tr(namedArgs: {'place': location.placeName!});

    return _Section(
      title: 'home_filters_radius'.tr(),
      value: draft.hasRadiusLimit
          ? 'home_filters_up_to'.tr(
              namedArgs: {
                'value': 'distance_km'.tr(namedArgs: {'distance': '${draft.radiusKm}'}),
              },
            )
          : 'home_filters_radius_any'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Slider(
            min: FarmFilters.minRadiusKm.toDouble(),
            max: FarmFilters.maxRadiusKm.toDouble(),
            divisions:
                (FarmFilters.maxRadiusKm - FarmFilters.minRadiusKm) ~/ FarmFilters.radiusStepKm,
            value: draft.radiusKm.toDouble(),
            onChanged: (value) =>
                cubit.updateDraft(draft.copyWith(radiusKm: value.round())),
          ),
          _RangeEnds(
            min: 'distance_km'.tr(namedArgs: {'distance': '${FarmFilters.minRadiusKm}'}),
            max: 'distance_km'.tr(namedArgs: {'distance': '${FarmFilters.maxRadiusKm}'}),
          ),
          SizedBox(height: 6.h),
          Text(
            hint,
            style: TextStyle(fontSize: 10.5.sp, height: 1.7, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDate(BuildContext context, FarmFilters draft, HomeCubit cubit) {
    // أرقام لاتينية كباقي أرقام التطبيق.
    final format = DateFormat('d MMM', context.locale.languageCode)..useNativeDigits = false;
    final now = DateTime.now();
    String range(DateSpan span) {
      final end = format.format(span.end);
      if (span.start == span.end) return end;
      if (span.start.month == span.end.month) return '${span.start.day} – $end';
      return '${format.format(span.start)} – $end';
    }

    String subtitle(DateFilter date) => switch (date) {
      DateFilter.any => 'date_any_sub'.tr(),
      DateFilter.weekend => range(upcomingWeekend(now)),
      DateFilter.week => range(nextSevenDays(now)),
    };

    return _Section(
      title: 'home_filters_date'.tr(),
      child: SizedBox(
        height: 54.h,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, date) in DateFilter.values.indexed) ...[
              if (index > 0) SizedBox(width: 9.w),
              Expanded(
                child: _Option(
                  label: 'date_${date.name}'.tr(),
                  subtitle: subtitle(date),
                  selected: draft.date == date,
                  onTap: () => cubit.updateDraft(draft.copyWith(date: date)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGuests(BuildContext context, FarmFilters draft, HomeCubit cubit) {
    final colors = context.colors;
    void setGuests(int guests) => cubit.updateDraft(draft.copyWith(guests: guests));

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'booking_guests_title'.tr(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5.sp,
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                'home_filters_guests_hint'.tr(),
                style: TextStyle(fontSize: 11.sp, color: colors.textSecondary),
              ),
            ],
          ),
        ),
        _StepButton(
          icon: Icons.remove,
          onPressed: draft.guests > 1 ? () => setGuests(draft.guests - 1) : null,
        ),
        SizedBox(
          width: 34.w,
          child: Text(
            '${draft.guests}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16.sp,
              color: colors.textPrimary,
            ),
          ),
        ),
        _StepButton(
          icon: Icons.add,
          onPressed: draft.guests < FarmFilters.maxGuestsInput
              ? () => setGuests(draft.guests + 1)
              : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _StepButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = onPressed == null ? colors.textSecondary.withValues(alpha: 0.4) : colors.primary;

    return IconButton.outlined(
      onPressed: onPressed,
      style: IconButton.styleFrom(side: BorderSide(color: ink, width: 1.4)),
      icon: Icon(icon, color: ink, size: 18.sp),
    );
  }
}

/// تسميتا طرفي المنزلق.
class _RangeEnds extends StatelessWidget {
  final String min;
  final String max;

  const _RangeEnds({required this.min, required this.max});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 10.5.sp, color: context.colors.textSecondary);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(min, style: style), Text(max, style: style)],
    );
  }
}

extension on BuildContext {
  LocationState watchLocation() => watch<LocationCubit>().state;
}

class _Section extends StatelessWidget {
  final String title;
  final String? value;
  final Widget child;

  const _Section({required this.title, required this.child, this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5.sp,
                color: colors.textPrimary,
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                  color: colors.primary,
                ),
              ),
          ],
        ),
        SizedBox(height: 11.h),
        child,
      ],
    );
  }
}

class _OptionWrap extends StatelessWidget {
  final List<Widget> options;

  const _OptionWrap({required this.options});

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8.w, runSpacing: 8.h, children: options);
}

class _Option extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(subtitle == null ? 19.r : 13.r);

    return Material(
      color: selected ? colors.primary : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: selected ? colors.primary : colors.border, width: 1.3),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: subtitle == null ? 15.w : 4.w,
            vertical: subtitle == null ? 8.h : 4.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 12.5.sp,
                  color: selected ? colors.surface : colors.textPrimary,
                ),
              ),
              if (subtitle != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      color: selected
                          ? colors.background.withValues(alpha: 0.7)
                          : colors.textSecondary,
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
