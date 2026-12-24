import 'package:equatable/equatable.dart';

import '../../../location/domain/entities/geo_point.dart';
import '../../../location/domain/services/region_catalog.dart';
import '../../domain/entities/farm_filters.dart';
import '../../domain/entities/home_farm.dart';

enum HomeView { map, list }

class HomeState extends Equatable {
  final List<HomeFarm> farms;
  final bool loading;
  final String? errorMessageKey;
  final HomeView view;
  final String query;
  final QuickChip? chip;
  final FarmFilters filters;

  /// نسخة التعديل أثناء فتح لوحة الفلاتر — لا تُطبَّق قبل "عرض النتائج".
  final FarmFilters? draft;
  final String? selectedId;
  final GeoPoint anchor;
  final bool anchorIsUser;
  final Set<String> favoriteIds;

  /// حالة مشتقة من زوم الخريطة (نخزّنها بدل الزوم نفسه لتفادي إعادة
  /// البناء مع كل إطار حركة).
  final bool clustered;
  final bool canZoomIn;
  final bool canZoomOut;

  const HomeState({
    this.farms = const [],
    this.loading = true,
    this.errorMessageKey,
    this.view = HomeView.map,
    this.query = '',
    this.chip,
    this.filters = const FarmFilters(),
    this.draft,
    this.selectedId,
    this.anchor = RegionCatalog.damascus,
    this.anchorIsUser = false,
    this.favoriteIds = const {},
    this.clustered = true,
    this.canZoomIn = true,
    this.canZoomOut = true,
  });

  /// [chip] و[draft] و[selectedId] لها أعلام مسح صريحة.
  HomeState copyWith({
    List<HomeFarm>? farms,
    bool? loading,
    String? errorMessageKey,
    HomeView? view,
    String? query,
    QuickChip? chip,
    bool clearChip = false,
    FarmFilters? filters,
    FarmFilters? draft,
    bool clearDraft = false,
    String? selectedId,
    bool clearSelection = false,
    GeoPoint? anchor,
    bool? anchorIsUser,
    Set<String>? favoriteIds,
    bool? clustered,
    bool? canZoomIn,
    bool? canZoomOut,
  }) {
    return HomeState(
      farms: farms ?? this.farms,
      loading: loading ?? this.loading,
      errorMessageKey: errorMessageKey,
      view: view ?? this.view,
      query: query ?? this.query,
      chip: clearChip ? null : (chip ?? this.chip),
      filters: filters ?? this.filters,
      draft: clearDraft ? null : (draft ?? this.draft),
      selectedId: clearSelection ? null : (selectedId ?? this.selectedId),
      anchor: anchor ?? this.anchor,
      anchorIsUser: anchorIsUser ?? this.anchorIsUser,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      clustered: clustered ?? this.clustered,
      canZoomIn: canZoomIn ?? this.canZoomIn,
      canZoomOut: canZoomOut ?? this.canZoomOut,
    );
  }

  @override
  List<Object?> get props => [
    farms,
    loading,
    errorMessageKey,
    view,
    query,
    chip,
    filters,
    draft,
    selectedId,
    anchor,
    anchorIsUser,
    favoriteIds,
    clustered,
    canZoomIn,
    canZoomOut,
  ];
}
