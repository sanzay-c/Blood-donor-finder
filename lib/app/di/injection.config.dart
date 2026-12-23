// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:blood_donor_finder/app/di/register_module.dart' as _i4;
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart'
    as _i1035;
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
import 'package:blood_donor_finder/features/history/data/datasources/history_remote_data_source.dart'
    as _i156;
import 'package:blood_donor_finder/features/history/data/repositories/history_repository_impl.dart'
    as _i664;
import 'package:blood_donor_finder/features/history/domain/repositories/history_repository.dart'
    as _i1058;
import 'package:blood_donor_finder/features/history/domain/usecases/get_donation_summary.dart'
    as _i114;
import 'package:blood_donor_finder/features/history/domain/usecases/list_my_donations.dart'
    as _i193;
import 'package:blood_donor_finder/features/history/domain/usecases/mark_donated.dart'
    as _i231;
import 'package:blood_donor_finder/features/history/presentation/bloc/confirm_donation_cubit.dart'
    as _i538;
import 'package:blood_donor_finder/features/history/presentation/bloc/history_donations_cubit.dart'
    as _i283;
import 'package:blood_donor_finder/features/history/presentation/bloc/history_overview_cubit.dart'
    as _i973;
import 'package:blood_donor_finder/features/history/presentation/bloc/pending_confirmations_cubit.dart'
    as _i692;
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
import 'package:blood_donor_finder/features/incoming/data/datasources/incoming_remote_data_source.dart'
    as _i269;
import 'package:blood_donor_finder/features/incoming/data/datasources/url_launcher_phone_action_launcher.dart'
    as _i456;
import 'package:blood_donor_finder/features/incoming/data/repositories/incoming_repository_impl.dart'
    as _i930;
import 'package:blood_donor_finder/features/incoming/domain/repositories/incoming_repository.dart'
    as _i465;
import 'package:blood_donor_finder/features/incoming/domain/repositories/phone_action_launcher.dart'
    as _i173;
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_contact.dart'
    as _i785;
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_incoming_request.dart'
    as _i96;
import 'package:blood_donor_finder/features/incoming/domain/usecases/list_incoming_requests.dart'
    as _i293;
import 'package:blood_donor_finder/features/incoming/domain/usecases/respond_to_request.dart'
    as _i398;
import 'package:blood_donor_finder/features/incoming/domain/usecases/withdraw_acceptance.dart'
    as _i285;
import 'package:blood_donor_finder/features/incoming/presentation/bloc/contact_cubit.dart'
    as _i1058;
import 'package:blood_donor_finder/features/incoming/presentation/bloc/incoming_detail_cubit.dart'
    as _i745;
import 'package:blood_donor_finder/features/incoming/presentation/bloc/incoming_list_cubit.dart'
    as _i698;
import 'package:blood_donor_finder/features/matching/data/datasources/matching_remote_data_source.dart'
    as _i496;
import 'package:blood_donor_finder/features/matching/data/repositories/matching_repository_impl.dart'
    as _i626;
import 'package:blood_donor_finder/features/matching/domain/repositories/matching_repository.dart'
    as _i738;
import 'package:blood_donor_finder/features/matching/domain/usecases/build_share_text.dart'
    as _i171;
import 'package:blood_donor_finder/features/matching/domain/usecases/close_request.dart'
    as _i558;
import 'package:blood_donor_finder/features/matching/domain/usecases/watch_search_progress.dart'
    as _i874;
import 'package:blood_donor_finder/features/matching/presentation/bloc/search_progress_cubit.dart'
    as _i45;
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
import 'package:blood_donor_finder/features/request/data/datasources/recent_hospitals_local_data_source.dart'
    as _i103;
import 'package:blood_donor_finder/features/request/data/datasources/request_remote_data_source.dart'
    as _i544;
import 'package:blood_donor_finder/features/request/data/datasources/url_launcher_directions_launcher.dart'
    as _i64;
import 'package:blood_donor_finder/features/request/data/providers/open_street_map_tile_provider.dart'
    as _i1013;
import 'package:blood_donor_finder/features/request/data/repositories/recent_hospitals_repository_impl.dart'
    as _i790;
import 'package:blood_donor_finder/features/request/data/repositories/request_repository_impl.dart'
    as _i35;
import 'package:blood_donor_finder/features/request/domain/repositories/directions_launcher.dart'
    as _i388;
import 'package:blood_donor_finder/features/request/domain/repositories/map_tile_provider.dart'
    as _i771;
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart'
    as _i387;
import 'package:blood_donor_finder/features/request/domain/usecases/build_timeline.dart'
    as _i543;
import 'package:blood_donor_finder/features/request/domain/usecases/create_blood_request.dart'
    as _i718;
import 'package:blood_donor_finder/features/request/domain/usecases/get_current_map_location.dart'
    as _i324;
import 'package:blood_donor_finder/features/request/domain/usecases/get_my_requests.dart'
    as _i194;
import 'package:blood_donor_finder/features/request/domain/usecases/get_recent_hospitals.dart'
    as _i675;
import 'package:blood_donor_finder/features/request/domain/usecases/get_request_detail.dart'
    as _i32;
import 'package:blood_donor_finder/features/request/domain/usecases/open_directions.dart'
    as _i693;
import 'package:blood_donor_finder/features/request/domain/usecases/save_recent_hospital.dart'
    as _i797;
import 'package:blood_donor_finder/features/request/domain/usecases/validate_request_draft.dart'
    as _i632;
import 'package:blood_donor_finder/features/request/presentation/bloc/create_request_cubit.dart'
    as _i239;
import 'package:blood_donor_finder/features/request/presentation/bloc/location_picker_cubit.dart'
    as _i257;
import 'package:blood_donor_finder/features/request/presentation/bloc/my_requests_cubit.dart'
    as _i44;
import 'package:blood_donor_finder/features/request/presentation/bloc/request_detail_cubit.dart'
    as _i48;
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
    gh.factory<_i171.BuildShareText>(() => const _i171.BuildShareText());
    gh.factory<_i543.BuildTimeline>(() => const _i543.BuildTimeline());
    gh.factory<_i632.ValidateRequestDraft>(
      () => const _i632.ValidateRequestDraft(),
    );
    await gh.lazySingletonAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i454.SupabaseClient>(() => registerModule.supabaseClient);
    gh.lazySingleton<_i1035.RequestRefreshSignal>(
      () => _i1035.RequestRefreshSignal(),
    );
    gh.lazySingleton<_i771.MapTileProvider>(
      () => const _i1013.OpenStreetMapTileProvider(),
    );
    gh.factory<_i461.LocaleCubit>(
      () => _i461.LocaleCubit(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i571.ThemeCubit>(
      () => _i571.ThemeCubit(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i173.PhoneActionLauncher>(
      () => const _i456.UrlLauncherPhoneActionLauncher(),
    );
    gh.lazySingleton<_i775.AppStartLocalDataSource>(
      () => _i775.AppStartLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i386.LocationService>(
      () => const _i144.GeolocatorLocationService(),
    );
    gh.lazySingleton<_i388.DirectionsLauncher>(
      () => const _i64.UrlLauncherDirectionsLauncher(),
    );
    gh.lazySingleton<_i103.RecentHospitalsLocalDataSource>(
      () => _i103.SharedPreferencesRecentHospitalsLocalDataSource(
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i387.RecentHospitalsRepository>(
      () => _i790.RecentHospitalsRepositoryImpl(
        gh<_i103.RecentHospitalsLocalDataSource>(),
      ),
    );
    gh.factory<_i693.OpenDirections>(
      () => _i693.OpenDirections(gh<_i388.DirectionsLauncher>()),
    );
    gh.lazySingleton<_i156.HistoryRemoteDataSource>(
      () => _i156.SupabaseHistoryRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i1038.ProfileRemoteDataSource>(
      () => _i1038.SupabaseProfileRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i269.IncomingRemoteDataSource>(
      () => _i269.SupabaseIncomingRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i822.HomeRemoteDataSource>(
      () => _i822.SupabaseHomeRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i594.DonorProfileRemoteDataSource>(
      () => _i594.SupabaseDonorProfileRemoteDataSource(
        gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i544.RequestRemoteDataSource>(
      () => _i544.SupabaseRequestRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i755.GetCurrentLocation>(
      () => _i755.GetCurrentLocation(gh<_i386.LocationService>()),
    );
    gh.factory<_i170.OpenSettings>(
      () => _i170.OpenSettings(gh<_i386.LocationService>()),
    );
    gh.factory<_i324.GetCurrentMapLocation>(
      () => _i324.GetCurrentMapLocation(gh<_i386.LocationService>()),
    );
    gh.lazySingleton<_i496.MatchingRemoteDataSource>(
      () => _i496.SupabaseMatchingRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i675.GetRecentHospitals>(
      () => _i675.GetRecentHospitals(gh<_i387.RecentHospitalsRepository>()),
    );
    gh.factory<_i797.SaveRecentHospital>(
      () => _i797.SaveRecentHospital(gh<_i387.RecentHospitalsRepository>()),
    );
    gh.lazySingleton<_i465.IncomingRepository>(
      () => _i930.IncomingRepositoryImpl(gh<_i269.IncomingRemoteDataSource>()),
    );
    gh.lazySingleton<_i609.AuthRemoteDataSource>(
      () => _i609.SupabaseAuthRemoteDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i166.AuthSessionDataSource>(
      () => _i166.SupabaseAuthSessionDataSource(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i1058.HistoryRepository>(
      () => _i664.HistoryRepositoryImpl(gh<_i156.HistoryRemoteDataSource>()),
    );
    gh.factory<_i114.GetDonationSummary>(
      () => _i114.GetDonationSummary(gh<_i1058.HistoryRepository>()),
    );
    gh.factory<_i193.ListMyDonations>(
      () => _i193.ListMyDonations(gh<_i1058.HistoryRepository>()),
    );
    gh.factory<_i231.MarkDonated>(
      () => _i231.MarkDonated(gh<_i1058.HistoryRepository>()),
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
    gh.lazySingleton<_i387.RequestRepository>(
      () => _i35.RequestRepositoryImpl(gh<_i544.RequestRemoteDataSource>()),
    );
    gh.lazySingleton<_i738.MatchingRepository>(
      () => _i626.MatchingRepositoryImpl(gh<_i496.MatchingRemoteDataSource>()),
    );
    gh.factory<_i433.HomeCubit>(
      () => _i433.HomeCubit(
        gh<_i201.GetMyDisplayName>(),
        gh<_i763.GetMyOpenRequests>(),
        gh<_i1034.GetDonationGapDays>(),
        gh<_i365.CalculateEligibility>(),
        gh<_i1035.RequestRefreshSignal>(),
      ),
    );
    gh.lazySingleton<_i301.ProfileRepository>(
      () => _i832.ProfileRepositoryImpl(gh<_i1038.ProfileRemoteDataSource>()),
    );
    gh.factory<_i718.CreateBloodRequest>(
      () => _i718.CreateBloodRequest(gh<_i387.RequestRepository>()),
    );
    gh.factory<_i194.GetMyRequests>(
      () => _i194.GetMyRequests(gh<_i387.RequestRepository>()),
    );
    gh.factory<_i257.LocationPickerCubit>(
      () => _i257.LocationPickerCubit(
        gh<_i324.GetCurrentMapLocation>(),
        gh<_i170.OpenSettings>(),
      ),
    );
    gh.factory<_i239.CreateRequestCubit>(
      () => _i239.CreateRequestCubit(
        gh<_i632.ValidateRequestDraft>(),
        gh<_i718.CreateBloodRequest>(),
        gh<_i675.GetRecentHospitals>(),
        gh<_i797.SaveRecentHospital>(),
        gh<_i763.GetMyOpenRequests>(),
      ),
    );
    gh.factory<_i44.MyRequestsCubit>(
      () => _i44.MyRequestsCubit(
        gh<_i194.GetMyRequests>(),
        gh<_i1035.RequestRefreshSignal>(),
      ),
    );
    gh.lazySingleton<_i815.DonorProfileRepository>(
      () => _i990.DonorProfileRepositoryImpl(
        gh<_i594.DonorProfileRemoteDataSource>(),
      ),
    );
    gh.factory<_i785.GetContact>(
      () => _i785.GetContact(gh<_i465.IncomingRepository>()),
    );
    gh.factory<_i96.GetIncomingRequest>(
      () => _i96.GetIncomingRequest(gh<_i465.IncomingRepository>()),
    );
    gh.factory<_i293.ListIncomingRequests>(
      () => _i293.ListIncomingRequests(gh<_i465.IncomingRepository>()),
    );
    gh.factory<_i398.RespondToRequest>(
      () => _i398.RespondToRequest(gh<_i465.IncomingRepository>()),
    );
    gh.factory<_i285.WithdrawAcceptance>(
      () => _i285.WithdrawAcceptance(gh<_i465.IncomingRepository>()),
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
    gh.factory<_i283.HistoryDonationsCubit>(
      () => _i283.HistoryDonationsCubit(
        gh<_i193.ListMyDonations>(),
        gh<_i1035.RequestRefreshSignal>(),
      ),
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
    gh.factory<_i745.IncomingDetailCubit>(
      () => _i745.IncomingDetailCubit(
        gh<_i96.GetIncomingRequest>(),
        gh<_i398.RespondToRequest>(),
        gh<_i285.WithdrawAcceptance>(),
        gh<_i693.OpenDirections>(),
      ),
    );
    gh.factory<_i818.EditDonorProfileCubit>(
      () => _i818.EditDonorProfileCubit(
        gh<_i831.GetMyDonorProfile>(),
        gh<_i195.SaveDonorProfile>(),
        gh<_i755.GetCurrentLocation>(),
        gh<_i170.OpenSettings>(),
      ),
    );
    gh.factory<_i558.CloseRequest>(
      () => _i558.CloseRequest(gh<_i738.MatchingRepository>()),
    );
    gh.factory<_i874.WatchSearchProgress>(
      () => _i874.WatchSearchProgress(gh<_i738.MatchingRepository>()),
    );
    gh.factory<_i973.HistoryOverviewCubit>(
      () => _i973.HistoryOverviewCubit(
        gh<_i114.GetDonationSummary>(),
        gh<_i831.GetMyDonorProfile>(),
        gh<_i1034.GetDonationGapDays>(),
        gh<_i365.CalculateEligibility>(),
        gh<_i1035.RequestRefreshSignal>(),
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
    gh.factory<_i1058.ContactCubit>(
      () => _i1058.ContactCubit(
        gh<_i785.GetContact>(),
        gh<_i173.PhoneActionLauncher>(),
      ),
    );
    gh.factory<_i1063.SplashCubit>(
      () => _i1063.SplashCubit(gh<_i519.GetAppStartState>()),
    );
    gh.factory<_i538.ConfirmDonationCubit>(
      () => _i538.ConfirmDonationCubit(
        gh<_i1034.GetDonationGapDays>(),
        gh<_i231.MarkDonated>(),
        gh<_i1035.RequestRefreshSignal>(),
      ),
    );
    gh.factory<_i823.DonorRegistrationCubit>(
      () => _i823.DonorRegistrationCubit(
        gh<_i755.GetCurrentLocation>(),
        gh<_i195.SaveDonorProfile>(),
        gh<_i170.OpenSettings>(),
      ),
    );
    gh.factory<_i711.LanguageChoiceCubit>(
      () => _i711.LanguageChoiceCubit(gh<_i65.SaveLanguageChosen>()),
    );
    gh.factory<_i584.OnboardingCubit>(
      () => _i584.OnboardingCubit(gh<_i801.SaveOnboardingSeen>()),
    );
    gh.factory<_i45.SearchProgressCubit>(
      () => _i45.SearchProgressCubit(
        gh<_i874.WatchSearchProgress>(),
        gh<_i558.CloseRequest>(),
      ),
    );
    gh.factory<_i692.PendingConfirmationsCubit>(
      () => _i692.PendingConfirmationsCubit(
        gh<_i293.ListIncomingRequests>(),
        gh<_i1035.RequestRefreshSignal>(),
      ),
    );
    gh.factory<_i544.ProfileCompletionCubit>(
      () => _i544.ProfileCompletionCubit(
        gh<_i91.GetMyProfile>(),
        gh<_i127.SaveMyProfile>(),
      ),
    );
    gh.factory<_i698.IncomingListCubit>(
      () => _i698.IncomingListCubit(gh<_i293.ListIncomingRequests>()),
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
    gh.factory<_i32.GetRequestDetail>(
      () => _i32.GetRequestDetail(
        gh<_i387.RequestRepository>(),
        gh<_i259.GetCurrentUser>(),
      ),
    );
    gh.factory<_i48.RequestDetailCubit>(
      () => _i48.RequestDetailCubit(
        gh<_i32.GetRequestDetail>(),
        gh<_i874.WatchSearchProgress>(),
        gh<_i558.CloseRequest>(),
        gh<_i543.BuildTimeline>(),
        gh<_i693.OpenDirections>(),
        gh<_i1035.RequestRefreshSignal>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i4.RegisterModule {}
