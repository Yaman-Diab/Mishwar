import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/farm_card.dart';
import '../../../location/presentation/widgets/location_labels.dart';
import '../../domain/services/farm_search.dart';

/// يحوّل نتيجة بحث إلى [FarmCard] — للقائمة ولمعاينة الدبوس.
class FarmResultCard extends StatelessWidget {
  final FarmSearchResult result;
  final bool fromUser;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final double? imageHeight;

  const FarmResultCard({
    super.key,
    required this.result,
    required this.fromUser,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    final farm = result.farm;

    return FarmCard(
      name: farm.name,
      region: regionDisplayName(farm.region),
      distance: distanceLabel(
        result.distanceKm,
        fromUser: fromUser,
        localeCode: context.locale.languageCode,
      ),
      rating: farm.rating,
      isVerified: farm.isVerified,
      pricePerDay: farm.pricePerDay,
      isFavorite: isFavorite,
      onTap: onTap,
      onToggleFavorite: onToggleFavorite,
      imageHeight: imageHeight,
    );
  }
}
