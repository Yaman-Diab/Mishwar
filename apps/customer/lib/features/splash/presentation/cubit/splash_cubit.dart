import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../../auth/domain/usecases/has_active_session.dart';
import '../../../onboarding/domain/usecases/has_seen_onboarding.dart';
import 'splash_state.dart';

/// اعتماد Splash على `domain/usecases` تبع Auth وOnboarding استثناء واعٍ
/// من قاعدة استقلال الميزات: قرار التوجيه بعد شاشة البداية هو بالضبط سبب
/// وجود Splash، فالاعتماد على عقديهما (واجهة لا تنفيذ) هنا أنسب من تكرار
/// منطقهما.
@injectable
class SplashCubit extends Cubit<SplashState> {
  final HasActiveSession _hasActiveSession;
  final HasSeenOnboarding _hasSeenOnboarding;

  SplashCubit(this._hasActiveSession, this._hasSeenOnboarding) : super(const SplashLoading());

  Future<void> resolveDestination() async {
    final session = await _hasActiveSession(const NoParams());
    // مستخدم مسجَّل يدخل مباشرة، دون تعريف ولا شاشة دخول.
    if (session.getOrElse(() => false)) {
      emit(const SplashDestinationHome());
      return;
    }

    final result = await _hasSeenOnboarding(const NoParams());
    result.fold(
      // فشل غير متوقع بقراءة العلامة المحلية: نعرض التعريف بدل ما
      // نخاطر بتخطّيه لمستخدم جديد فعلياً.
      (failure) => emit(const SplashDestinationOnboarding()),
      (seen) => emit(
        seen ? const SplashDestinationLogin() : const SplashDestinationOnboarding(),
      ),
    );
  }
}
