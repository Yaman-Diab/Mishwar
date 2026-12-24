import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/farm_details/presentation/models/farm_details_sample_data.dart';

/// ⚠️ صفحة التفاصيل تعرض مزرعة تجريبية واحدة فقط (لا تستقبل معرّفاً بعد)،
/// فلا نفتحها إلا لتلك المزرعة كي لا تظهر تفاصيل مزرعة غير التي ضُغطت.
Future<void> openFarmDetails(BuildContext context, String farmId) async {
  if (farmId == FarmDetailsSampleData.demoFarmId) {
    await context.push('/farm-details');
    return;
  }
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text('farm_details_pending_toast'.tr())));
}
