import 'package:blood_donor_finder/app/pages/app_shell.dart';
import 'package:blood_donor_finder/app/pages/coming_soon_page.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/app/router/auth_route_guard.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/pages/complete_profile_page.dart';
import 'package:blood_donor_finder/features/auth/presentation/pages/account_suspended_page.dart';
import 'package:blood_donor_finder/features/auth/presentation/pages/email_login_page.dart';
import 'package:blood_donor_finder/features/auth/presentation/pages/otp_verification_page.dart';
import 'package:blood_donor_finder/features/auth/presentation/pages/password_reset_page.dart';
import 'package:blood_donor_finder/features/home/presentation/pages/home_page.dart';
import 'package:blood_donor_finder/features/history/presentation/pages/history_donations_page.dart';
import 'package:blood_donor_finder/features/history/presentation/pages/history_page.dart';
import 'package:blood_donor_finder/features/incoming/presentation/pages/incoming_detail_page.dart';
import 'package:blood_donor_finder/features/matching/presentation/pages/searching_donors_page.dart';
import 'package:blood_donor_finder/features/profile/presentation/pages/donor_profile_page.dart';
import 'package:blood_donor_finder/features/profile/presentation/pages/donor_registration_page.dart';
import 'package:blood_donor_finder/features/profile/presentation/pages/edit_donor_profile_page.dart';
import 'package:blood_donor_finder/features/profile/presentation/pages/profile_tab_page.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/presentation/pages/create_request_page.dart';
import 'package:blood_donor_finder/features/request/presentation/pages/my_requests_page.dart';
import 'package:blood_donor_finder/features/request/presentation/pages/request_detail_page.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/presentation/pages/blocked_users_page.dart';
import 'package:blood_donor_finder/features/safety/presentation/pages/report_page.dart';
import 'package:blood_donor_finder/features/settings/presentation/pages/data_use_page.dart';
import 'package:blood_donor_finder/features/settings/presentation/pages/delete_account_page.dart';
import 'package:blood_donor_finder/features/settings/presentation/pages/edit_account_page.dart';
import 'package:blood_donor_finder/features/settings/presentation/pages/settings_page.dart';
import 'package:blood_donor_finder/features/splash/presentation/pages/language_choice_page.dart';
import 'package:blood_donor_finder/features/splash/presentation/pages/onboarding_page.dart';
import 'package:blood_donor_finder/features/splash/presentation/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Creates the application [GoRouter] configuration.
GoRouter createAppRouter({
  required SessionCubit sessionCubit,
  required Listenable refreshListenable,
}) {
  return GoRouter(
    initialLocation: AppRoutes.splashPath,
    refreshListenable: refreshListenable,
    redirect: (context, state) => AuthRouteGuard.redirect(
      path: state.uri.path,
      session: sessionCubit.state,
      isPhoneEdit: state.uri.queryParameters['mode'] == 'phone',
      isSignUp: state.uri.queryParameters['flow'] == 'signup',
    ),
    routes: [
      GoRoute(
        name: AppRoutes.accountSuspendedName,
        path: AppRoutes.accountSuspendedPath,
        builder: (context, state) => const AccountSuspendedPage(),
      ),
      GoRoute(
        name: AppRoutes.splashName,
        path: AppRoutes.splashPath,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        name: AppRoutes.languageName,
        path: AppRoutes.languagePath,
        builder: (context, state) => const LanguageChoicePage(),
      ),
      GoRoute(
        name: AppRoutes.onboardingName,
        path: AppRoutes.onboardingPath,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        name: AppRoutes.loginName,
        path: AppRoutes.loginPath,
        builder: (context, state) => EmailLoginPage(
          initialEmail: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        name: AppRoutes.otpName,
        path: AppRoutes.otpPath,
        builder: (context, state) {
          final rawEmail = state.uri.queryParameters['email']?.trim() ?? '';
          if (rawEmail.isEmpty) {
            return EmailLoginPage(initialEmail: rawEmail);
          }
          return OtpVerificationPage(
            email: rawEmail,
            isSignUp: state.uri.queryParameters['flow'] == 'signup',
          );
        },
      ),
      GoRoute(
        name: AppRoutes.passwordResetName,
        path: AppRoutes.passwordResetPath,
        builder: (context, state) => const PasswordResetPage(),
      ),
      GoRoute(
        name: AppRoutes.completeProfileName,
        path: AppRoutes.completeProfilePath,
        builder: (context, state) => CompleteProfilePage(
          isPhoneEdit: state.uri.queryParameters['mode'] == 'phone',
          requiresPassword: state.uri.queryParameters['mode'] == 'signup',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.homeName,
                path: AppRoutes.homePath,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.requestsName,
                path: AppRoutes.requestsPath,
                builder: (context, state) => const MyRequestsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.historyName,
                path: AppRoutes.historyPath,
                builder: (context, state) => const HistoryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.profileName,
                path: AppRoutes.profilePath,
                builder: (context, state) => const ProfileTabPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        name: AppRoutes.settingsName,
        path: AppRoutes.settingsPath,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        name: AppRoutes.settingsAccountName,
        path: AppRoutes.settingsAccountPath,
        builder: (context, state) => const EditAccountPage(),
      ),
      GoRoute(
        name: AppRoutes.settingsDataUseName,
        path: AppRoutes.settingsDataUsePath,
        builder: (context, state) => const DataUsePage(),
      ),
      GoRoute(
        name: AppRoutes.settingsBlockedName,
        path: AppRoutes.settingsBlockedPath,
        builder: (context, state) => const BlockedUsersPage(),
      ),
      GoRoute(
        name: AppRoutes.safetyReportName,
        path: AppRoutes.safetyReportPath,
        builder: (context, state) => ReportPage(
          matchId: state.pathParameters['matchId'] ?? '',
          role: state.uri.queryParameters['role'] == SafetyRole.requester.name
              ? SafetyRole.requester
              : SafetyRole.donor,
        ),
      ),
      GoRoute(
        name: AppRoutes.settingsDeleteAccountName,
        path: AppRoutes.settingsDeleteAccountPath,
        builder: (context, state) => const DeleteAccountPage(),
      ),
      GoRoute(
        name: AppRoutes.historyDonationsName,
        path: AppRoutes.historyDonationsPath,
        builder: (context, state) => const HistoryDonationsPage(),
      ),
      GoRoute(
        name: AppRoutes.notificationsName,
        path: AppRoutes.notificationsPath,
        builder: (context, state) => ComingSoonPage(
          title: context.l10n.homeNotifications,
          body: context.l10n.notificationsPlaceholderBody,
          icon: Icons.notifications_none_rounded,
          showBack: true,
        ),
      ),
      GoRoute(
        name: AppRoutes.newRequestName,
        path: AppRoutes.newRequestPath,
        builder: (context, state) {
          final extra = state.extra;
          return CreateRequestPage(
            initialDraft: extra is NewRequestDraft ? extra : null,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.requestSearchingName,
        path: AppRoutes.requestSearchingPath,
        builder: (context, state) =>
            SearchingDonorsPage(requestId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        name: AppRoutes.requestDetailsName,
        path: AppRoutes.requestDetailsPath,
        builder: (context, state) =>
            RequestDetailPage(requestId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        name: AppRoutes.incomingDetailName,
        path: AppRoutes.incomingDetailPath,
        builder: (context, state) =>
            IncomingDetailPage(matchId: state.pathParameters['matchId'] ?? ''),
      ),
      GoRoute(
        name: AppRoutes.donorRegisterName,
        path: AppRoutes.donorRegisterPath,
        builder: (context, state) => const DonorRegistrationPage(),
      ),
      GoRoute(
        name: AppRoutes.donorProfileName,
        path: AppRoutes.donorProfilePath,
        builder: (context, state) => const DonorProfilePage(),
      ),
      GoRoute(
        name: AppRoutes.donorEditName,
        path: AppRoutes.donorEditPath,
        builder: (context, state) => const EditDonorProfilePage(),
      ),
    ],
  );
}
