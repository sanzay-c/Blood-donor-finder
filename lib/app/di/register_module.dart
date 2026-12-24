import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/config/app_env.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers third-party and async dependencies for `injectable`.
@module
abstract class RegisterModule {
  @preResolve
  @lazySingleton
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  @lazySingleton
  SupabaseClient get supabaseClient => Supabase.instance.client;

  @lazySingleton
  AppEnv get appEnv => getIt<AppEnv>();
}
