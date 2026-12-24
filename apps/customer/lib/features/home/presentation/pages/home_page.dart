import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/farm_navigation.dart';
import '../../../location/domain/entities/location_snapshot.dart';
import '../../../location/domain/services/geo_distance.dart';
import '../../../location/domain/services/region_catalog.dart';
import '../../../location/presentation/cubit/location_cubit.dart';
import '../../../location/presentation/cubit/location_state.dart';
import '../../../location/presentation/widgets/location_labels.dart';
import '../../../location/presentation/widgets/location_prompt_overlay.dart';
import '../../domain/services/farm_search.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/farm_preview_sheet.dart';
import '../widgets/farm_result_card.dart';
import '../widgets/filters_sheet.dart';
import '../widgets/home_empty_results.dart';
import '../widgets/home_map_view.dart';
import '../widgets/home_search_header.dart';
import '../widgets/map_controls.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeCubit>(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> with WidgetsBindingObserver {
  /// أبعد من هذا عن دمشق لا ننقل الكاميرا تلقائياً (خريطة بلا مزارع).
  static const double _autoRecenterWithinKm = 100;

  final MapController _map = MapController();
  String? _localeCode;

  HomeCubit get _home => context.read<HomeCubit>();
  LocationCubit get _location => context.read<LocationCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncAnchor(_location.state);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localeCode = context.locale.languageCode;
    if (localeCode != _localeCode) {
      _localeCode = localeCode;
      _home.load(localeCode);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // ربما غيّر المستخدم الإذن أو شغّل خدمة الموقع من الإعدادات.
    if (state == AppLifecycleState.resumed) _location.refresh(localeCode: _localeCode!);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _map.dispose();
    super.dispose();
  }

  void _syncAnchor(LocationState location) =>
      _home.setAnchor(location.anchor, isUser: location.isFromUser);

  void _toast(String message, {SnackBarAction? action}) {
    final colors = context.colors;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          backgroundColor: colors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
          margin: EdgeInsets.fromLTRB(18.w, 0, 18.w, 90.h),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _toastLocationUnavailable(LocationState location) {
    SnackBarAction settings() => SnackBarAction(
      label: 'location_open_settings'.tr(),
      textColor: context.colors.secondary,
      onPressed: _location.openSettings,
    );

    switch (location.access) {
      case LocationAccess.denied:
        _toast('location_toast_denied'.tr(), action: settings());
      case LocationAccess.serviceDisabled:
        _toast('location_toast_service_off'.tr(), action: settings());
      case LocationAccess.undecided:
        _toast('location_toast_declined'.tr());
      case LocationAccess.granted:
      case null:
        _toast('location_error_generic'.tr());
    }
  }

  Future<void> _allowLocation() async {
    await _location.requestAccess(localeCode: _localeCode!);
    if (!mounted) return;
    final location = _location.state;
    final point = location.point;
    if (point == null) return _toastLocationUnavailable(location);

    if (distanceKmBetween(RegionCatalog.damascus, point) <= _autoRecenterWithinKm) {
      _map.move(toLatLng(point), HomeCubit.clusterBelowZoom);
    }
    _toast('location_toast_sorted'.tr());
  }

  void _declineLocation() {
    _location.dismissPrompt();
    _toast('location_toast_declined'.tr());
  }

  Future<void> _recenter() async {
    if (_location.state.point == null) {
      await _location.requestAccess(localeCode: _localeCode!);
      if (!mounted) return;
    }
    final location = _location.state;
    final point = location.point;
    if (point == null) return _toastLocationUnavailable(location);

    _map.move(toLatLng(point), 13);
    _toast(
      location.placeName == null
          ? 'location_toast_recentered'.tr()
          : 'location_toast_recentered_near'.tr(namedArgs: {'place': location.placeName!}),
    );
  }

  void _zoomBy(double delta) {
    final zoom = (_map.camera.zoom + delta).clamp(HomeCubit.minZoom, HomeCubit.maxZoom);
    _home.clearSelection();
    _map.move(_map.camera.center, zoom);
  }

  /// قد تتغيّر المفضلة بالشاشة التالية، فنعيد قراءتها عند العودة.
  Future<void> _visit(Future<Object?> Function() open) async {
    await open();
    if (mounted) await _home.reloadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationCubit, LocationState>(
          listenWhen: (previous, current) => previous.anchor != current.anchor,
          listener: (context, location) => _syncAnchor(location),
        ),
        BlocListener<HomeCubit, HomeState>(
          listenWhen: (_, current) => current.errorMessageKey != null,
          listener: (context, state) => _toast(state.errorMessageKey!.tr()),
        ),
      ],
      child: Scaffold(
        backgroundColor: context.colors.background,
        resizeToAvoidBottomInset: false,
        body: BlocBuilder<HomeCubit, HomeState>(builder: _buildBody),
      ),
    );
  }

  Widget _buildBody(BuildContext context, HomeState state) {
    final location = context.watch<LocationCubit>().state;
    final isMap = state.view == HomeView.map;
    final results = searchFarms(
      farms: state.farms,
      filters: state.filters,
      chip: state.chip,
      query: state.query,
      anchor: state.anchor,
      sortByDistance: state.anchorIsUser,
      regionLabel: regionDisplayName,
    );
    final selected = results.where((r) => r.farm.id == state.selectedId).firstOrNull;
    final padding = MediaQuery.paddingOf(context);
    final bottomGap = math.max(padding.bottom, 8.h) + 16.h;

    Widget card(FarmSearchResult result, {double? imageHeight}) => FarmResultCard(
      result: result,
      fromUser: state.anchorIsUser,
      isFavorite: state.favoriteIds.contains(result.farm.id),
      onTap: () => _visit(() => openFarmDetails(context, result.farm.id)),
      onToggleFavorite: () => _home.toggleFavorite(result.farm.id),
      imageHeight: imageHeight,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: Offstage(
            offstage: !isMap,
            child: TickerMode(
              enabled: isMap,
              child: HomeMapView(
                controller: _map,
                results: results,
                clustered: state.clustered,
                selectedId: state.selectedId,
                userPoint: location.point,
                onSelect: _home.select,
                onBackgroundTap: () {
                  FocusScope.of(context).unfocus();
                  _home.clearSelection();
                },
                onZoomChanged: _home.onMapZoomChanged,
              ),
            ),
          ),
        ),
        if (!isMap)
          Positioned.fill(
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: EdgeInsets.fromLTRB(
                      20.w,
                      padding.top + 130.h,
                      20.w,
                      bottomGap + 80.h,
                    ),
                    children: [
                      if (results.isEmpty)
                        HomeEmptyResults(onReset: _home.resetAll)
                      else
                        for (final result in results)
                          Padding(
                            key: ValueKey(result.farm.id),
                            padding: EdgeInsets.only(bottom: 14.h),
                            child: card(result),
                          ),
                    ],
                  ),
          ),
        Positioned(
          top: padding.top + 12.h,
          left: 0,
          right: 0,
          child: HomeSearchHeader(
            query: state.query,
            chip: state.chip,
            activeFilters: state.filters.activeCount,
            onQueryChanged: _home.setQuery,
            onChipTap: _home.toggleChip,
            onOpenFilters: () => showFiltersSheet(context),
          ),
        ),
        if (isMap)
          PositionedDirectional(
            end: 18.w,
            bottom: bottomGap + 70.h,
            child: MapControls(
              onZoomIn: state.canZoomIn ? () => _zoomBy(1) : null,
              onZoomOut: state.canZoomOut ? () => _zoomBy(-1) : null,
              onRecenter: _recenter,
              hasLocation: location.point != null,
            ),
          ),
        // بالخريطة فقط — بالقائمة كانت ستغطّي أسعار الكروت.
        if (isMap)
          PositionedDirectional(
            start: 18.w,
            bottom: bottomGap,
            child: HomeShortcuts(
              onFavorites: () => _visit(() => context.push('/favorites')),
              onBookings: () => _visit(() => context.push('/my-bookings')),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: bottomGap,
          child: Center(
            child: ViewToggleButton(
              isMap: isMap,
              resultCount: results.length,
              onTap: _home.toggleView,
            ),
          ),
        ),
        // الخريطة بلا نتائج: نوضّح السبب بدل خريطة فارغة صامتة.
        if (isMap && !state.loading && results.isEmpty)
          Center(
            child: Card(
              margin: EdgeInsets.symmetric(horizontal: 32.w),
              child: Padding(
                padding: EdgeInsets.all(22.r),
                child: HomeEmptyResults(onReset: _home.resetAll),
              ),
            ),
          ),
        if (isMap && selected != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FarmPreviewSheet(
              onClose: _home.clearSelection,
              child: card(selected, imageHeight: 132.h),
            ),
          ),
        if (location.shouldPrompt)
          Positioned.fill(
            child: LocationPromptOverlay(onAllow: _allowLocation, onLater: _declineLocation),
          ),
      ],
    );
  }
}
