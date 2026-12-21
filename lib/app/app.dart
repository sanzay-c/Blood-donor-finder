import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_router.dart';
import 'package:blood_donor_finder/app/router/session_refresh_listenable.dart';
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/core/theme/theme_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Root application widget configuring ScreenUtil, DI Blocs, theme, l10n, and router.
class BloodDonorFinderApp extends StatefulWidget {
  const BloodDonorFinderApp({super.key});

  @override
  State<BloodDonorFinderApp> createState() => _BloodDonorFinderAppState();
}

class _BloodDonorFinderAppState extends State<BloodDonorFinderApp> {
  late final SessionCubit _sessionCubit;
  late final SessionRefreshListenable _refreshListenable;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _sessionCubit = getIt<SessionCubit>()..start();
    _refreshListenable = SessionRefreshListenable(_sessionCubit.stream);
    _router = createAppRouter(
      sessionCubit: _sessionCubit,
      refreshListenable: _refreshListenable,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _refreshListenable.dispose();
    _sessionCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => getIt<ThemeCubit>()),
        BlocProvider<LocaleCubit>(create: (_) => getIt<LocaleCubit>()),
        BlocProvider<SessionCubit>.value(value: _sessionCubit),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return BlocBuilder<LocaleCubit, Locale>(
                builder: (context, locale) {
                  return MaterialApp.router(
                    onGenerateTitle: (context) =>
                        AppLocalizations.of(context).appName,
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.light(locale: locale),
                    darkTheme: AppTheme.dark(locale: locale),
                    themeMode: themeMode,
                    locale: locale,
                    supportedLocales: LocaleCubit.supportedLocales,
                    localizationsDelegates: const [
                      AppLocalizations.delegate,
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    routerConfig: _router,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
