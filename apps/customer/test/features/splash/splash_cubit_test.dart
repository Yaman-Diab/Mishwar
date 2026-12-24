import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mashwar_core/mashwar_core.dart';
import 'package:mashwar_customer/features/auth/domain/repositories/auth_repository.dart';
import 'package:mashwar_customer/features/auth/domain/usecases/has_active_session.dart';
import 'package:mashwar_customer/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:mashwar_customer/features/onboarding/domain/usecases/has_seen_onboarding.dart';
import 'package:mashwar_customer/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:mashwar_customer/features/splash/presentation/cubit/splash_state.dart';

class _FakeAuth implements AuthRepository {
  final bool session;

  _FakeAuth(this.session);

  @override
  Future<Either<Failure, bool>> hasActiveSession() async => Right(session);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeOnboarding implements OnboardingRepository {
  final bool seen;

  _FakeOnboarding(this.seen);

  @override
  Future<Either<Failure, bool>> hasSeenOnboarding() async => Right(seen);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<SplashState> resolve({required bool session, required bool seen}) async {
    final cubit = SplashCubit(
      HasActiveSession(_FakeAuth(session)),
      HasSeenOnboarding(_FakeOnboarding(seen)),
    );
    await cubit.resolveDestination();
    final state = cubit.state;
    await cubit.close();
    return state;
  }

  test('a signed-in user goes straight home', () async {
    expect(await resolve(session: true, seen: true), const SplashDestinationHome());
    expect(await resolve(session: true, seen: false), const SplashDestinationHome());
  });

  test('a signed-out user sees onboarding once, then login', () async {
    expect(await resolve(session: false, seen: false), const SplashDestinationOnboarding());
    expect(await resolve(session: false, seen: true), const SplashDestinationLogin());
  });
}
