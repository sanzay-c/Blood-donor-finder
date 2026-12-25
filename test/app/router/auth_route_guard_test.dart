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
          AppRoutes.requestDetailsLocation('req-1'),
          AppRoutes.incomingDetailLocation('match-1'),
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
        AppRoutes.requestDetailsLocation('req-1'),
        AppRoutes.incomingDetailLocation('match-1'),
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

    test('protects nested request detail paths', () {
      expect(
        AuthRouteGuard.redirect(path: '/requests/req-1', session: session),
        AppRoutes.loginPath,
      );
      expect(
        AuthRouteGuard.redirect(path: '/requests', session: session),
        AppRoutes.loginPath,
      );
      expect(
        AuthRouteGuard.redirect(path: '/requests-export', session: session),
        isNull,
      );
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.incomingDetailLocation('match-1'),
          session: session,
        ),
        AppRoutes.loginPath,
      );
    });

    test('protects safety and blocked-users routes', () {
      for (final path in [
        AppRoutes.safetyReportLocation('match-1', role: 'donor'),
        AppRoutes.safetyReportLocation('match-1', role: 'requester'),
        AppRoutes.settingsBlockedPath,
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
        AppRoutes.requestDetailsLocation('req-1'),
        AppRoutes.incomingDetailLocation('match-1'),
        AppRoutes.donorRegisterPath,
        AppRoutes.donorProfilePath,
        AppRoutes.donorEditPath,
        AppRoutes.safetyReportLocation('match-1', role: 'donor'),
        AppRoutes.settingsPath,
        AppRoutes.settingsBlockedPath,
      ]) {
        expect(
          AuthRouteGuard.redirect(path: path, session: session),
          AppRoutes.completeProfilePath,
        );
      }
    });

    test('preserves signup mode when OTP verification authenticates', () {
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.otpPath,
          session: session,
          isSignUp: true,
        ),
        '${AppRoutes.completeProfilePath}?mode=signup',
      );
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
        AppRoutes.requestDetailsLocation('req-1'),
        AppRoutes.incomingDetailLocation('match-1'),
        AppRoutes.donorRegisterPath,
        AppRoutes.donorProfilePath,
        AppRoutes.donorEditPath,
      ]) {
        expect(AuthRouteGuard.redirect(path: path, session: session), isNull);
      }
    });

    test('allows safety and blocked-users routes after profile completion', () {
      for (final path in [
        AppRoutes.safetyReportLocation('match-1', role: 'donor'),
        AppRoutes.settingsBlockedPath,
      ]) {
        expect(AuthRouteGuard.redirect(path: path, session: session), isNull);
      }
    });

    test('allows phone edit mode through complete-profile only', () {
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.completeProfilePath,
          session: session,
          isPhoneEdit: true,
        ),
        isNull,
      );
      for (final path in [
        AppRoutes.languagePath,
        AppRoutes.onboardingPath,
        AppRoutes.loginPath,
        AppRoutes.otpPath,
      ]) {
        expect(
          AuthRouteGuard.redirect(
            path: path,
            session: session,
            isPhoneEdit: true,
          ),
          AppRoutes.homePath,
        );
      }
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.completeProfilePath,
          session: session,
        ),
        AppRoutes.homePath,
      );
      for (final path in [
        AppRoutes.homePath,
        AppRoutes.newRequestPath,
        AppRoutes.requestDetailsLocation('req-1'),
      ]) {
        expect(
          AuthRouteGuard.redirect(
            path: path,
            session: session,
            isPhoneEdit: true,
          ),
          isNull,
        );
      }
    });
  });

  group('suspended account', () {
    const suspendedProfile = Profile(
      id: 'user-1',
      email: 'donor@example.com',
      fullName: 'Asha Rai',
      phone: '+9779812345678',
      isSuspended: true,
    );
    const suspendedSession = SessionAuthenticated(
      user: AppUser(id: 'user-1', email: 'donor@example.com'),
      profile: suspendedProfile,
    );

    test('allows only suspended and delete-account routes', () {
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.accountSuspendedPath,
          session: suspendedSession,
        ),
        isNull,
      );
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.settingsDeleteAccountPath,
          session: suspendedSession,
        ),
        isNull,
      );
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.homePath,
          session: suspendedSession,
        ),
        AppRoutes.accountSuspendedPath,
      );
    });
  });

  group('phone edit redirect rules', () {
    test('does not bypass authentication or profile completion', () {
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.completeProfilePath,
          session: const SessionUnauthenticated(),
          isPhoneEdit: true,
        ),
        AppRoutes.loginPath,
      );
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.completeProfilePath,
          session: authenticatedIncomplete,
          isPhoneEdit: true,
        ),
        isNull,
      );
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.homePath,
          session: authenticatedIncomplete,
          isPhoneEdit: true,
        ),
        AppRoutes.completeProfilePath,
      );
      expect(
        AuthRouteGuard.redirect(
          path: AppRoutes.requestDetailsLocation('req-1'),
          session: authenticatedIncomplete,
          isPhoneEdit: true,
        ),
        AppRoutes.completeProfilePath,
      );
    });
  });
}
