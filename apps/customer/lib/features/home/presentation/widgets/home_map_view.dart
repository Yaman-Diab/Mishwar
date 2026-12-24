import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../../location/domain/entities/geo_point.dart';
import '../../domain/services/farm_search.dart';
import '../cubit/home_cubit.dart';
import 'map_markers.dart';

LatLng toLatLng(GeoPoint point) => LatLng(point.latitude, point.longitude);

/// خريطة flutter_map ببلاطات OpenStreetMap.
class HomeMapView extends StatelessWidget {
  final MapController controller;
  final List<FarmSearchResult> results;
  final bool clustered;
  final String? selectedId;
  final GeoPoint? userPoint;
  final ValueChanged<String> onSelect;
  final VoidCallback onBackgroundTap;
  final ValueChanged<double> onZoomChanged;

  const HomeMapView({
    super.key,
    required this.controller,
    required this.results,
    required this.clustered,
    required this.selectedId,
    required this.userPoint,
    required this.onSelect,
    required this.onBackgroundTap,
    required this.onZoomChanged,
  });

  static const LatLng _initialCenter = LatLng(33.57, 36.15);
  static const double _initialZoom = 10;
  static const double _clusterTapZoom = 12;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: _initialCenter,
        initialZoom: _initialZoom,
        minZoom: HomeCubit.minZoom,
        maxZoom: HomeCubit.maxZoom,
        backgroundColor: colors.border,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onTap: (_, _) => onBackgroundTap(),
        onPositionChanged: (camera, _) => onZoomChanged(camera.zoom),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.mishwar',
        ),
        MarkerLayer(
          markers: [
            if (userPoint != null)
              Marker(
                point: toLatLng(userPoint!),
                width: 50.r,
                height: 50.r,
                child: const UserDot(),
              ),
            ..._farmMarkers(),
          ],
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Text(
                'map_attribution'.tr(),
                textDirection: ui.TextDirection.ltr,
                style: TextStyle(fontSize: 9.sp, color: colors.textSecondary),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Marker> _farmMarkers() {
    final singles = <FarmSearchResult>[];
    final markers = <Marker>[];

    if (clustered) {
      final byRegion = <String, List<FarmSearchResult>>{};
      for (final result in results) {
        byRegion.putIfAbsent(result.farm.region, () => []).add(result);
      }
      for (final group in byRegion.values) {
        if (group.length == 1) {
          singles.add(group.single);
          continue;
        }
        double average(double Function(FarmSearchResult) read) =>
            group.map(read).reduce((a, b) => a + b) / group.length;
        final center = LatLng(
          average((r) => r.farm.location.latitude),
          average((r) => r.farm.location.longitude),
        );
        final size = (group.length > 2 ? 50 : 44).r;
        markers.add(
          Marker(
            point: center,
            width: size,
            height: size,
            child: ClusterBubble(
              count: group.length,
              onTap: () => controller.move(center, _clusterTapZoom),
            ),
          ),
        );
      }
    } else {
      singles.addAll(results);
    }

    // المختار يُرسم أخيراً ليبقى فوق غيره.
    singles.sort((a, b) => (a.farm.id == selectedId ? 1 : 0) - (b.farm.id == selectedId ? 1 : 0));

    for (final result in singles) {
      markers.add(
        Marker(
          point: toLatLng(result.farm.location),
          width: 110.w,
          height: 72.h,
          alignment: Alignment.topCenter,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: PricePin(
              farm: result.farm,
              selected: result.farm.id == selectedId,
              onTap: () => onSelect(result.farm.id),
            ),
          ),
        ),
      );
    }
    return markers;
  }
}
