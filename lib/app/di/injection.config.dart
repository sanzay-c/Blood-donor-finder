// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:blood_donor_finder/app/di/register_module.dart' as _i4;
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart' as _i461;
import 'package:blood_donor_finder/core/theme/theme_cubit.dart' as _i571;
import 'package:blood_donor_finder/features/auth/data/datasources/auth_remote_data_source.dart'
    as _i609;
import 'package:blood_donor_finder/features/auth/data/datasources/profile_remote_data_source.dart'
    as _i1038;
import 'package:blood_donor_finder/features/auth/data/repositories/auth_repository_impl.dart'
    as _i288;
import 'package:blood_donor_finder/features/auth/data/repositories/profile_repository_impl.dart'
    as _i832;
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart'
    as _i948;
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart'
    as _i301;
import 'package:blood_donor_finder/features/auth/domain/usecases/get_current_user.dart'
    as _i259;
import 'package:blood_donor_finder/features/auth/domain/usecases/get_my_profile.dart'
    as _i91;
import 'package:blood_donor_finder/features/auth/domain/usecases/save_my_profile.dart'
    as _i127;
import 'package:blood_donor_finder/features/auth/domain/usecases/send_email_otp.dart'
    as _i180;
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_out.dart'
    as _i1062;
import 'package:blood_donor_finder/features/auth/domain/usecases/verify_email_otp.dart'
    as _i719;
import 'package:blood_donor_finder/features/auth/domain/usecases/watch_auth_state.dart'
    as _i209;
import 'package:blood_donor_finder/features/auth/presentation/bloc/auth_cubit.dart'
    as _i659;
import 'package:blood_donor_finder/features/auth/presentation/bloc/profile_completion_cubit.dart'
    as _i544;
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart'
    as _i145;
import 'package:blood_donor_finder/features/home/data/datasources/home_remote_data_source.dart'
    as _i822;
import 'package:blood_donor_finder/features/home/data/repositories/home_repository_impl.dart'
    as _i683;
import 'package:blood_donor_finder/features/home/domain/repositories/home_repository.dart'
    as _i962;
import 'package:blood_donor_finder/features/home/domain/usecases/calculate_eligibility.dart'
    as _i365;
import 'package:blood_donor_finder/features/home/domain/usecases/get_donation_gap_days.dart'
    as _i1034;
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_display_name.dart'
    as _i201;
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_open_requests.dart'
    as _i763;
import 'package:blood_donor_finder/features/home/domain/usecases/get_nearby_requests.dart'
    as _i945;
import 'package:blood_donor_finder/features/home/domain/usecases/is_compatible.dart'
    as _i878;
import 'package:blood_donor_finder/features/home/presentation/bloc/home_cubit.dart'
    as _i433;
import 'package:blood_donor_finder/features/home/presentation/bloc/nearby_requests_cubit.dart'
    as _i739;
import 'package:blood_donor_finder/features/profile/data/datasources/donor_profile_remote_data_source.dart'
    as _i594;
import 'package:blood_donor_finder/features/profile/data/repositories/donor_profile_repository_impl.dart'
    as _i990;
import 'package:blood_donor_finder/features/profile/data/services/geolocator_location_service.dart'
    as _i144;
import 'package:blood_donor_finder/features/profile/domain/repositories/donor_profile_repository.dart'
    as _i815;
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart'
    as _i386;
import 'package:blood_donor_finder/features/profile/domain/usecases/get_current_location.dart'
    as _i755;
import 'package:blood_donor_finder/features/profile/domain/usecases/get_my_donor_profile.dart'
    as _i831;
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart'
    as _i170;
import 'package:blood_donor_finder/features/profile/domain/usecases/save_donor_profile.dart'
    as _i195;
import 'package:blood_donor_finder/features/profile/domain/usecases/set_availability.dart'
    as _i93;
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_profile_cubit.dart'
    as _i797;
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_registration_cubit.dart'
    as _i823;
import 'package:blood_donor_finder/features/profile/presentation/bloc/edit_donor_profile_cubit.dart'
    as _i818;
import 'package:blood_donor_finder/features/splash/data/datasources/app_start_local_datasource.dart'
    as _i775;
import 'package:blood_donor_finder/features/splash/data/datasources/auth_session_datasource.dart'
    as _i166;
import 'package:blood_donor_finder/features/splash/data/repositories/app_start_repository_impl.dart'
    as _i361;
import 'package:blood_donor_finder/features/splash/domain/repositories/app_start_repository.dart'
    as _i268;
import 'package:blood_donor_finder/features/splash/domain/usecases/get_app_start_state.dart'
    as _i519;
import 'package:blood_donor_finder/features/splash/domain/usecases/save_language_chosen.dart'
    as _i65;
import 'package:blood_donor_finder/features/splash/domain/usecases/save_onboarding_seen.dart'
    as _i801;
import 'package:blood_donor_finder/features/splash/presentation/bloc/language_choice_cubit.dart'
    as _i711;
import 'package:blood_donor_finder/features/splash/presentation/bloc/onboarding_cubit.dart'
    as _i584;
import 'package:blood_donor_finder/features/splash/presentation/bloc/splash_cubit.dart'
    as _i1063;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i365.CalculateEligibility>(
      () => const _i365.CalculateEligibility(),
    );
    gh.factory<_i878.IsCompatible>(() => const _i878.IsCompatible());
    await gh.lazySingletonAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i454.SupabaseClient>(() => registerModule.supabaseClient);
    gh.factory<_i461.LocaleCubit>(
      () => _i461.LocaleCubit(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i571.ThemeCubit>(
      () => _i571.ThemeCubit(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i775.AppStartLocalDataSource>(
      () => _i775.AppStartLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i386.LocationService>(
      () => const _i144.GeolocatorLocationService(),
    );
    gh.lazySingleton<_i1038.ProfileRemoteDataSource>(
      () => _i1038.SupabaseProfileRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i822.HomeRemoteDataSource>(
      () => _i822.SupabaseHomeRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i594.DonorProfileRemoteDataSource>(
      () => _i594.SupabaseDonorProfileRemoteDataSource(
        gh<_i454.SupabaseClient>(),
      ),
    );
    gh.factory<_i755.GetCurrentLocation>(
      () => _i755.GetCurrentLocation(gh<_i386.LocationService>()),
    );
    gh.factory<_i170.OpenSettings>(
      () => _i170.OpenSettings(gh<_i386.LocationService>()),
    );
    gh.lazySingleton<_i609.AuthRemoteDataSource>(
      () => _i609.SupabaseAuthRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i166.AuthSessionDataSource>(
      () => _i166.SupabaseAuthSessionDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i962.HomeRepository>(
      () => _i683.HomeRepositoryImpl(gh<_i822.HomeRemoteDataSource>()),
    );
    gh.factory<_i1034.GetDonationGapDays>(
      () => _i1034.GetDonationGapDays(gh<_i962.HomeRepository>()),
    );
    gh.factory<_i201.GetMyDisplayName>(
      () => _i201.GetMyDisplayName(gh<_i962.HomeRepository>()),
    );
    gh.factory<_i763.GetMyOpenRequests>(
      () => _i763.GetMyOpenRequests(gh<_i962.HomeRepository>()),
    );
    gh.factory<_i945.GetNearbyRequests>(
      () => _i945.GetNearbyRequests(gh<_i962.HomeRepository>()),
    );
    gh.lazySingleton<_i268.AppStartRepository>(
      () => _i361.AppStartRepositoryImpl(
        gh<_i775.AppStartLocalDataSource>(),
        gh<_i166.AuthSessionDataSource>(),
      ),
    );
    gh.lazySingleton<_i301.ProfileRepository>(
      () => _i832.ProfileRepositoryImpl(gh<_i1038.ProfileRemoteDataSource>()),
    );
    gh.lazySingleton<_i815.DonorProfileRepository>(
      () => _i990.DonorProfileRepositoryImpl(
        gh<_i594.DonorProfileRemoteDataSource>(),
      ),
    );
    gh.factory<_i831.GetMyDonorProfile>(
      () => _i831.GetMyDonorProfile(gh<_i815.DonorProfileRepository>()),
    );
    gh.factory<_i195.SaveDonorProfile>(
      () => _i195.SaveDonorProfile(gh<_i815.DonorProfileRepository>()),
    );
    gh.factory<_i93.SetAvailability>(
      () => _i93.SetAvailability(gh<_i815.DonorProfileRepository>()),
    );
    gh.factory<_i65.SaveLanguageChosen>(
      () => _i65.SaveLanguageChosen(gh<_i268.AppStartRepository>()),
    );
    gh.factory<_i801.SaveOnboardingSeen>(
      () => _i801.SaveOnboardingSeen(gh<_i268.AppStartRepository>()),
    );
    gh.factory<_i797.DonorProfileCubit>(
      () => _i797.DonorProfileCubit(
        gh<_i831.GetMyDonorProfile>(),
        gh<_i93.SetAvailability>(),
      ),
    );
    gh.factory<_i91.GetMyProfile>(
      () => _i91.GetMyProfile(gh<_i301.ProfileRepository>()),
    );
    gh.factory<_i127.SaveMyProfile>(
      () => _i127.SaveMyProfile(gh<_i301.ProfileRepository>()),
    );
    gh.lazySingleton<_i948.AuthRepository>(
      () => _i288.AuthRepositoryImpl(gh<_i609.AuthRemoteDataSource>()),
    );
    gh.factory<_i818.EditDonorProfileCubit>(
      () => _i818.EditDonorProfileCubit(
        gh<_i831.GetMyDonorProfile>(),
        gh<_i195.SaveDonorProfile>(),
        gh<_i755.GetCurrentLocation>(),
        gh<_i170.OpenSettings>(),
      ),
    );
    gh.factory<_i739.NearbyRequestsCubit>(
      () => _i739.NearbyRequestsCubit(
        gh<_i945.GetNearbyRequests>(),
        gh<_i755.GetCurrentLocation>(),
        gh<_i170.OpenSettings>(),
        gh<_i878.IsCompatible>(),
      ),
    );
    gh.factory<_i519.GetAppStartState>(
      () => _i519.GetAppStartState(
        gh<_i268.AppStartRepository>(),
        gh<_i301.ProfileRepository>(),
      ),
    );
    gh.factory<_i1063.SplashCubit>(
      () => _i1063.SplashCubit(gh<_i519.GetAppStartState>()),
    );
    gh.factory<_i823.DonorRegistrationCubit>(
      () => _i823.DonorRegistrationCubit(
        gh<_i755.GetCurrentLocation>(),
        gh<_i195.SaveDonorProfile>(),
        gh<_i170.OpenSettings>(),
      ),
    );
    gh.factory<_i433.HomeCubit>(
      () => _i433.HomeCubit(
        gh<_i201.GetMyDisplayName>(),
        gh<_i763.GetMyOpenRequests>(),
        gh<_i1034.GetDonationGapDays>(),
        gh<_i365.CalculateEligibility>(),
      ),
    );
    gh.factory<_i711.LanguageChoiceCubit>(
      () => _i711.LanguageChoiceCubit(gh<_i65.SaveLanguageChosen>()),
    );
    gh.factory<_i584.OnboardingCubit>(
      () => _i584.OnboardingCubit(gh<_i801.SaveOnboardingSeen>()),
    );
    gh.factory<_i544.ProfileCompletionCubit>(
      () => _i544.ProfileCompletionCubit(
        gh<_i91.GetMyProfile>(),
        gh<_i127.SaveMyProfile>(),
      ),
    );
    gh.factory<_i259.GetCurrentUser>(
      () => _i259.GetCurrentUser(gh<_i948.AuthRepository>()),
    );
    gh.factory<_i180.SendEmailOtp>(
      () => _i180.SendEmailOtp(gh<_i948.AuthRepository>()),
    );
    gh.factory<_i1062.SignOut>(
      () => _i1062.SignOut(gh<_i948.AuthRepository>()),
    );
    gh.factory<_i719.VerifyEmailOtp>(
      () => _i719.VerifyEmailOtp(gh<_i948.AuthRepository>()),
    );
    gh.factory<_i209.WatchAuthState>(
      () => _i209.WatchAuthState(gh<_i948.AuthRepository>()),
    );
    gh.factory<_i145.SessionCubit>(
      () => _i145.SessionCubit(
        gh<_i209.WatchAuthState>(),
        gh<_i259.GetCurrentUser>(),
        gh<_i91.GetMyProfile>(),
        gh<_i1062.SignOut>(),
      ),
    );
    gh.factory<_i659.AuthCubit>(
      () =>
          _i659.AuthCubit(gh<_i180.SendEmailOtp>(), gh<_i719.VerifyEmailOtp>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i4.RegisterModule {}
