import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/get_location.dart';
import '../../domain/usecases/open_location_settings.dart';
import 'location_state.dart';

/// Cubit على مستوى التطبيق (يُوفَّر في main) — مصدر واحد لموقع المستخدم
/// لكل الشاشات التي تعرض المسافة.
@injectable
class LocationCubit extends Cubit<LocationState> {
  final GetLocation _getLocation;
  final OpenLocationSettings _openSettings;

  LocationCubit(this._getLocation, this._openSettings) : super(const LocationState());

  /// فحص صامت (بلا نافذة إذن) — عند الإقلاع والعودة من الإعدادات.
  Future<void> refresh({required String localeCode}) => _load(false, localeCode);

  Future<void> requestAccess({required String localeCode}) => _load(true, localeCode);

  void dismissPrompt() => emit(state.copyWith(promptDismissed: true));

  Future<void> openSettings() async {
    final access = state.access;
    if (access != null) await _openSettings(access);
  }

  Future<void> _load(bool request, String localeCode) async {
    // نافذة إذن النظام تُطلق حدث "resumed"، فلا نسمح بفحص متزامن معها.
    if (state.locating) return;
    emit(state.copyWith(locating: true, promptDismissed: request ? true : null));

    final result = await _getLocation(
      GetLocationParams(requestPermission: request, localeCode: localeCode),
    );
    if (isClosed) return;

    result.fold(
      (_) => emit(state.copyWith(locating: false)),
      (snapshot) => emit(
        LocationState(
          access: snapshot.access,
          point: snapshot.point,
          placeName: snapshot.placeName,
          promptDismissed: state.promptDismissed,
        ),
      ),
    );
  }
}
