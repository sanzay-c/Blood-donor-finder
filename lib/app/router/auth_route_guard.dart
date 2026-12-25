import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';

/// Pure redirect rules driven by the app-wide session state.
abstract final class AuthRouteGuard {
  static String? redirect({
    required String path,
    required SessionState session,
    bool isPhoneEdit = false,
    bool isSignUp = false,
  }) {
    if (session is SessionAuthenticated && session.profile.isSuspended) {
      if (path == AppRoutes.accountSuspendedPath ||
          path == AppRoutes.settingsDeleteAccountPath) {
        return null;
      }
      return AppRoutes.accountSuspendedPath;
    }

    if (path == AppRoutes.splashPath) {
      return null;
    }
    if (path == AppRoutes.passwordResetPath) {
      return null;
    }

    return switch (session) {
      SessionLoading() || SessionFailure() => null,
      SessionUnauthenticated() => _redirectUnauthenticated(path),
      SessionAuthenticated(:final isProfileComplete) => _redirectAuthenticated(
        path,
        isProfileComplete: isProfileComplete,
        isPhoneEdit: isPhoneEdit,
        isSignUp: isSignUp,
      ),
    };
  }

  static const Set<String> _protectedPaths = {
    AppRoutes.completeProfilePath,
    AppRoutes.homePath,
    AppRoutes.requestsPath,
    AppRoutes.historyPath,
    AppRoutes.profilePath,
    AppRoutes.settingsPath,
    AppRoutes.notificationsPath,
    AppRoutes.newRequestPath,
    AppRoutes.donorRegisterPath,
    AppRoutes.donorProfilePath,
    AppRoutes.donorEditPath,
  };

  static String? _redirectUnauthenticated(String path) {
    if (_isProtected(path)) {
      return AppRoutes.loginPath;
    }
    return null;
  }

  static bool _isProtected(String path) {
    return _protectedPaths.contains(path) ||
        path.startsWith('${AppRoutes.requestsPath}/') ||
        path.startsWith('${AppRoutes.settingsPath}/') ||
        path.startsWith('/incoming/') ||
        path.startsWith('/safety/');
  }

  static String? _redirectAuthenticated(
    String path, {
    required bool isProfileComplete,
    required bool isPhoneEdit,
    required bool isSignUp,
  }) {
    if (!isProfileComplete) {
      if (path == AppRoutes.completeProfilePath) {
        return null;
      }
      return isSignUp
          ? '${AppRoutes.completeProfilePath}?mode=signup'
          : AppRoutes.completeProfilePath;
    }

    const authFlowPaths = {
      AppRoutes.languagePath,
      AppRoutes.onboardingPath,
      AppRoutes.loginPath,
      AppRoutes.otpPath,
      AppRoutes.completeProfilePath,
    };
    if (authFlowPaths.contains(path) &&
        !(path == AppRoutes.completeProfilePath && isPhoneEdit)) {
      return AppRoutes.homePath;
    }
    return null;
  }
}
