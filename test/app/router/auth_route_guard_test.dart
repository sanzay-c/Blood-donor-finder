import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/app/router/auth_route_guard.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const user = AppUser(id: 'user-1', email: 'donor@example.com');
  const completeProfile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
  );
  const incompleteProfile = Profile(id: 'user-1', email: 'donor@example.com');
  const authenticatedComplete = SessionAuthenticated(
    user: user,
    profile: completeProfile,
  );
  const authenticatedIncomplete = SessionAuthenticated(
    user: user,
    profile: incompleteProfile,
  );

  group('splash', () {
    test('never redirects from the splash path', () {
      for (final session in <SessionState>[
        const SessionLoading(),
        const SessionUnauthenticated(),
        authenticatedComplete,
        authenticatedIncomplete,
        const SessionFailure(UnknownFailure()),
      ]) {
        expect(
          AuthRouteGuard.redirect(path: AppRoutes.splashPath, session: session),
          isNull,
        );
      }
    });
  });

  group('loading and failure', () {
    test('leave every path untouched', () {
      for (final session in <SessionState>[
        const SessionLoading(),
        const SessionFailure(NetworkFailure()),
      ]) {
        for (final path in [
          AppRoutes.loginPath,
          AppRoutes.otpPath,
          AppRoutes.completeProfilePath,
          AppRoutes.homePath,
          AppRoutes.requestsPath,
          AppRoutes.historyPath,
          AppRoutes.profilePath,
          AppRoutes.notificationsPath,
          AppRoutes.newRequestPath,
          AppRoutes.donorRegisterPath,
          AppRoutes.donorProfilePath,
          AppRoutes.donorEditPath,
        ]) {
          expect(AuthRouteGuard.redirect(path: path, session: session), isNull);
        }
      }
    });
  });

  group('unauthenticated', () {
    const session = SessionUnauthenticated();

    test('sends profile and home routes to login', () {
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.completeProfilePath,
          session: session,
        ),
        AppRoutes.loginPath,
      );
      expect(
        AuthRouteGuard.redirect(path: AppRoutes.homePath, session: session),
        AppRoutes.loginPath,
      );
      for (final path in [
        AppRoutes.requestsPath,
        AppRoutes.historyPath,
        AppRoutes.profilePath,
        AppRoutes.notificationsPath,
        AppRoutes.newRequestPath,
        AppRoutes.donorRegisterPath,
        AppRoutes.donorProfilePath,
        AppRoutes.donorEditPath,
      ]) {
        expect(
          AuthRouteGuard.redirect(path: path, session: session),
          AppRoutes.loginPath,
        );
      }
    });

    test('allows public auth flow routes', () {
      for (final path in [
        AppRoutes.languagePath,
        AppRoutes.onboardingPath,
        AppRoutes.loginPath,
        AppRoutes.otpPath,
      ]) {
        expect(AuthRouteGuard.redirect(path: path, session: session), isNull);
      }
    });
  });

  group('authenticated with incomplete profile', () {
    const session = authenticatedIncomplete;

    test('allows complete-profile only', () {
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.completeProfilePath,
          session: session,
        ),
        isNull,
      );
    });

    test('sends all other app routes to complete-profile', () {
      for (final path in [
        AppRoutes.languagePath,
        AppRoutes.onboardingPath,
        AppRoutes.loginPath,
        AppRoutes.otpPath,
        AppRoutes.homePath,
        AppRoutes.requestsPath,
        AppRoutes.historyPath,
        AppRoutes.profilePath,
        AppRoutes.notificationsPath,
        AppRoutes.newRequestPath,
        AppRoutes.donorRegisterPath,
        AppRoutes.donorProfilePath,
        AppRoutes.donorEditPath,
      ]) {
        expect(
          AuthRouteGuard.redirect(path: path, session: session),
          AppRoutes.completeProfilePath,
        );
      }
    });
  });

  group('authenticated with complete profile', () {
    const session = authenticatedComplete;

    test('sends auth flow routes to home', () {
      for (final path in [
        AppRoutes.languagePath,
        AppRoutes.onboardingPath,
        AppRoutes.loginPath,
        AppRoutes.otpPath,
        AppRoutes.completeProfilePath,
      ]) {
        expect(
          AuthRouteGuard.redirect(path: path, session: session),
          AppRoutes.homePath,
        );
      }
    });

    test('allows home, tabs, and donor routes', () {
      for (final path in [
        AppRoutes.homePath,
        AppRoutes.requestsPath,
        AppRoutes.historyPath,
        AppRoutes.profilePath,
        AppRoutes.notificationsPath,
        AppRoutes.newRequestPath,
        AppRoutes.donorRegisterPath,
        AppRoutes.donorProfilePath,
        AppRoutes.donorEditPath,
      ]) {
        expect(AuthRouteGuard.redirect(path: path, session: session), isNull);
      }
    });
  });
}
