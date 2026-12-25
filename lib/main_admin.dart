import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/config/app_env.dart';
import 'package:blood_donor_finder/core/config/flavor.dart';
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/core/theme/theme_cubit.dart';
import 'package:blood_donor_finder/features/admin/app/admin_router.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_auth_cubit.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await getIt.reset(dispose: false);

  const appEnvironment = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  final flavor = appEnvironment.toLowerCase() == 'prod'
      ? Flavor.prod
      : Flavor.dev;
  final env = await AppEnv.load(flavor);
  if (!getIt.isRegistered<AppEnv>()) {
    getIt.registerSingleton<AppEnv>(env);
  }

  await Supabase.initialize(
    url: env.supabaseUrl,
    publishableKey: env.supabasePublishableKey,
  );
  await configureDependencies(flavor.injectableEnv);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(const BloodDonorFinderAdminApp());
}

class BloodDonorFinderAdminApp extends StatefulWidget {
  const BloodDonorFinderAdminApp({super.key});

  @override
  State<BloodDonorFinderAdminApp> createState() =>
      _BloodDonorFinderAdminAppState();
}

class _BloodDonorFinderAdminAppState extends State<BloodDonorFinderAdminApp> {
  late final AdminAuthCubit _authCubit;
  late final AdminAuthRefreshListenable _refreshListenable;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authCubit = getIt<AdminAuthCubit>()..start();
    _refreshListenable = AdminAuthRefreshListenable(_authCubit.stream);
    _router = createAdminRouter(
      authCubit: _authCubit,
      refreshListenable: _refreshListenable,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _refreshListenable.dispose();
    unawaited(_authCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => getIt<ThemeCubit>()),
        BlocProvider<LocaleCubit>(create: (_) => getIt<LocaleCubit>()),
        BlocProvider<AdminAuthCubit>.value(value: _authCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp.router(
                debugShowCheckedModeBanner: false,
                onGenerateTitle: (_) => 'Blood Donor Finder — Admin',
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
      ),
    );
  }
}
