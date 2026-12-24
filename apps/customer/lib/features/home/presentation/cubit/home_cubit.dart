import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../../favorites/domain/usecases/add_favorite.dart';
import '../../../favorites/domain/usecases/get_favorites.dart';
import '../../../favorites/domain/usecases/remove_favorite.dart';
import '../../../location/domain/entities/geo_point.dart';
import '../../domain/entities/farm_filters.dart';
import '../../domain/usecases/get_home_farms.dart';
import 'home_state.dart';

@injectable
class HomeCubit extends Cubit<HomeState> {
  static const double minZoom = 8;
  static const double maxZoom = 16;
  static const double clusterBelowZoom = 11;

  final GetHomeFarms _getFarms;
  final GetFavorites _getFavorites;
  final AddFavorite _addFavorite;
  final RemoveFavorite _removeFavorite;

  /// معرّفات لها طلب مفضلة جارٍ — نتجاهل النقر المكرر حتى يكتمل.
  final Set<String> _favoritesInFlight = {};

  HomeCubit(this._getFarms, this._getFavorites, this._addFavorite, this._removeFavorite)
    : super(const HomeState());

  Future<void> load(String localeCode) async {
    final result = await _getFarms(localeCode);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, errorMessageKey: failure.message)),
      (farms) => emit(state.copyWith(loading: false, farms: farms)),
    );
    await reloadFavorites();
  }

  /// الفشل هنا صامت: القلوب تبقى فارغة ولا نزعج المستخدم عند الفتح.
  Future<void> reloadFavorites() async {
    final result = await _getFavorites(const NoParams());
    if (isClosed) return;
    result.fold(
      (_) {},
      (favorites) => emit(
        state.copyWith(favoriteIds: {for (final favorite in favorites) favorite.farmId}),
      ),
    );
  }

  Future<void> toggleFavorite(String farmId) async {
    if (!_favoritesInFlight.add(farmId)) return;
    final adding = !state.favoriteIds.contains(farmId);
    _setFavorite(farmId, adding);

    final result = adding
        ? await _addFavorite(AddFavoriteParams(farmId: farmId))
        : await _removeFavorite(RemoveFavoriteParams(farmId: farmId));
    _favoritesInFlight.remove(farmId);
    if (isClosed) return;

    result.fold((failure) {
      _setFavorite(farmId, !adding);
      emit(state.copyWith(errorMessageKey: failure.message));
    }, (_) {});
  }

  void _setFavorite(String farmId, bool isFavorite) {
    final ids = Set<String>.of(state.favoriteIds);
    isFavorite ? ids.add(farmId) : ids.remove(farmId);
    emit(state.copyWith(favoriteIds: ids));
  }

  void setAnchor(GeoPoint anchor, {required bool isUser}) =>
      emit(state.copyWith(anchor: anchor, anchorIsUser: isUser));

  void toggleView() => emit(
    state.copyWith(
      view: state.view == HomeView.map ? HomeView.list : HomeView.map,
      clearSelection: true,
    ),
  );

  void setQuery(String query) => emit(state.copyWith(query: query, clearSelection: true));

  void toggleChip(QuickChip chip) => emit(
    state.chip == chip
        ? state.copyWith(clearChip: true, clearSelection: true)
        : state.copyWith(chip: chip, clearSelection: true),
  );

  void openFilters() => emit(state.copyWith(draft: state.filters, clearSelection: true));

  void updateDraft(FarmFilters draft) => emit(state.copyWith(draft: draft));

  void applyDraft() => emit(
    state.copyWith(filters: state.draft, clearDraft: true, clearSelection: true),
  );

  void discardDraft() => emit(state.copyWith(clearDraft: true));

  /// يشمل نص البحث أيضاً، وإلا قد يبقى "لا نتائج" بعد التصفير.
  void resetAll() => emit(
    state.copyWith(
      filters: const FarmFilters(),
      query: '',
      clearChip: true,
      clearDraft: true,
      clearSelection: true,
    ),
  );

  void select(String farmId) => emit(state.copyWith(selectedId: farmId));

  void clearSelection() => emit(state.copyWith(clearSelection: true));

  void onMapZoomChanged(double zoom) => emit(
    state.copyWith(
      clustered: zoom < clusterBelowZoom,
      canZoomIn: zoom < maxZoom,
      canZoomOut: zoom > minZoom,
    ),
  );
}
