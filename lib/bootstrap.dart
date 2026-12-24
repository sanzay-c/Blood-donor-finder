import 'dart:async';

import 'package:blood_donor_finder/app/app.dart';
import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/config/app_env.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/core/config/flavor.dart';
import 'package:blood_donor_finder/features/auth/data/dev/dev_dummy_auth.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:blood_donor_finder/features/home/data/dev/dev_dummy_home_repository.dart';
import 'package:blood_donor_finder/features/home/domain/repositories/home_repository.dart';
import 'package:blood_donor_finder/features/history/data/dev/dev_dummy_history_repository.dart';
import 'package:blood_donor_finder/features/history/domain/repositories/history_repository.dart';
import 'package:blood_donor_finder/features/matching/data/dev/dev_dummy_matching_repository.dart';
import 'package:blood_donor_finder/features/matching/domain/repositories/matching_repository.dart';
import 'package:blood_donor_finder/features/profile/data/dev/dev_dummy_donor_profile_repository.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/donor_profile_repository.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_repository.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/sync_pending_language.dart';
import 'package:blood_donor_finder/features/splash/data/datasources/auth_session_datasource.dart';
import 'package:blood_donor_finder/features/splash/data/dev/dev_dummy_auth_session_data_source.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared application startup routine parameterized by [flavor].
Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();

  final env = await AppEnv.load(flavor);
  getIt.registerSingleton<AppEnv>(env);

  await Supabase.initialize(
    url: env.supabaseUrl,
    publishableKey: env.supabasePublishableKey,
  );

  await configureDependencies(flavor.injectableEnv);

  if (flavor == Flavor.dev && kDebugMode) {
    final backend = DevDummyBackend();
    final requestStore = DevDummyRequestStore();
    getIt.allowReassignment = true;
    getIt
      ..registerLazySingleton<AuthRepository>(
        () => DevDummyAuthRepository(backend),
      )
      ..registerLazySingleton<ProfileRepository>(
        () => DevDummyProfileRepository(backend),
      )
      ..registerLazySingleton<DevDummyDonorProfileRepository>(
        DevDummyDonorProfileRepository.new,
      )
      ..registerLazySingleton<DonorProfileRepository>(
        () => getIt<DevDummyDonorProfileRepository>(),
      )
      ..registerLazySingleton<HistoryRepository>(
        () => DevDummyHistoryRepository(
          requestStore,
          getIt<DevDummyDonorProfileRepository>(),
        ),
      )
      ..registerLazySingleton<HomeRepository>(
        () => DevDummyHomeRepository(backend, requestStore),
      )
      ..registerLazySingleton<RequestRepository>(
        () => DevDummyRequestRepository(requestStore),
      )
      ..registerLazySingleton<MatchingRepository>(
        () => DevDummyMatchingRepository(requestStore),
      )
      ..registerLazySingleton<AuthSessionDataSource>(
        () => DevDummyAuthSessionDataSource(backend),
      );
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  unawaited(getIt<SyncPendingLanguage>()(const NoParams()));

  runApp(const BloodDonorFinderApp());
}
