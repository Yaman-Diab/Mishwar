# مشوار — تعليمات العمل

منصة حجز مزارع واستراحات ريفية بسوريا (Flutter + Supabase). البنية العامة
في [README.md](README.md).

**قبل أي عمل اقرأ [docs/HANDOFF.md](docs/HANDOFF.md)**: الوضع الحالي
والمطلوب مرتّباً حسب الأهمية. حدّثه عند إنجاز بند منه.

## قرارات معمارية ملزمة

- Clean Architecture لكل feature: `data/` و`domain/` و`presentation/`.
- Cubit فقط لإدارة الحالة، بلا Bloc/Events.
- `get_it` + `injectable`. بعد إضافة صنف مسجَّل: `dart run build_runner build`.
- `Either<Failure, T>` من dartz. استثناءات Supabase تتحوّل إلى `Failure` بطبقة الـdata.
- UseCase واحد لكل عملية، يُستدعى عبر `call()`.
- الملفات `snake_case` والأصناف `PascalCase`.
- أسماء الجداول من `SupabaseTables`، والتسجيل عبر `appLogger`.

## الواجهة

- لا نص ثابت بالكود: كل نص عبر `.tr()`، والمفتاح يُضاف إلى `ar.json` و`en.json` معاً.
- دعم العربية (RTL) والإنكليزية، والوضعين الفاتح والداكن عبر `context.colors`.
- المقاسات عبر `flutter_screenutil`.
- الالتزام بصياغة وثيقة SRS بالنصوص والمصطلحات.
- عند استيراد easy_localization استخدم `ui.TextDirection` من `dart:ui`، لأن
  `intl` يحجب `TextDirection`.
- `Icons.arrow_forward_ios` ينعكس تلقائياً بالعربية، فلا تعكسه يدوياً.

## أسلوب التنفيذ

- تنفيذ التصاميم باحترافية، بلا تكرار، مع فصل المنطق والانتباه للأخطاء
  المنطقية بالتصميم نفسه.
- widget مشترك فقط حين يصير له أكثر من مستهلك فعلي.
- إذا افترض التصميم شيئاً غير موجود بالخلفية فلا يُزيَّف النجاح: علّق بـ`⚠️`
  واعرض السلوك الصادق الأقرب.
- شاشة "حجوزاتي" بلا مؤقّت لحالة "بانتظار الرد" (قرار المالك).
- commit وpush عند الطلب فقط. لا يُرفع `.env` ولا أي مفتاح.

## التشغيل

```
cd apps/customer
flutter pub get
flutter analyze
flutter test
flutter run
```

ملف `apps/customer/.env` لازم يكون موجوداً (انسخه من `.env.example`).
