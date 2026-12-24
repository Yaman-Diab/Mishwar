import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/location_snapshot.dart';

/// permission_handler للإذن، geolocator لخدمة الموقع والإحداثيات،
/// geocoding لاسم البلدة.
@lazySingleton
class DeviceLocationDataSource {
  /// permission_handler على الويب لا ينفّذ إلا `Permission.location`.
  static Permission get _permission =>
      kIsWeb ? Permission.location : Permission.locationWhenInUse;

  Future<LocationAccess> access({required bool request}) async {
    var status = await _permission.status;
    if (!status.isGranted && !status.isLimited && request) {
      // نتيجة request() وحدها تكشف الرفض النهائي على أندرويد، لا status.
      status = await _permission.request();
    }

    if (status.isGranted || status.isLimited) {
      return await Geolocator.isLocationServiceEnabled()
          ? LocationAccess.granted
          : LocationAccess.serviceDisabled;
    }
    if (status.isPermanentlyDenied || status.isRestricted) return LocationAccess.denied;
    return LocationAccess.undecided;
  }

  Future<GeoPoint?> currentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return GeoPoint(position.latitude, position.longitude);
    } catch (e, st) {
      appLogger.w('getCurrentPosition failed', error: e, stackTrace: st);
      try {
        final last = await Geolocator.getLastKnownPosition();
        return last == null ? null : GeoPoint(last.latitude, last.longitude);
      } catch (_) {
        // غير مدعومة على الويب.
        return null;
      }
    }
  }

  /// أفضل جهد: الفشل (بلا شبكة/منصة غير مدعومة) لا يُعطّل شيئاً.
  Future<String?> placeName(GeoPoint point, String localeCode) async {
    try {
      final marks = await Geocoding(locale: Locale(localeCode))
          .placemarkFromCoordinates(point.latitude, point.longitude)
          .timeout(const Duration(seconds: 5));
      for (final mark in marks) {
        final name = mark.locality?.isNotEmpty == true ? mark.locality : mark.subAdministrativeArea;
        if (name != null && name.isNotEmpty) return name;
      }
    } catch (e) {
      appLogger.w('reverse geocoding failed', error: e);
    }
    return null;
  }

  Future<void> openSettings(LocationAccess access) async {
    if (access == LocationAccess.serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await openAppSettings();
    }
  }
}
