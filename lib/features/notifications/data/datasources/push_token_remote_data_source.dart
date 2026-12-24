import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/features/notifications/domain/constants/notification_constants.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class PushTokenRemoteDataSource {
  Future<void> unregisterToken(String token);
}

@LazySingleton(as: PushTokenRemoteDataSource)
class SupabasePushTokenRemoteDataSource implements PushTokenRemoteDataSource {
  const SupabasePushTokenRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<void> unregisterToken(String token) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return;
    }
    try {
      await _client
          .from('device_tokens')
          .delete()
          .eq('user_id', userId)
          .eq('token', token);
    } on PostgrestException {
      throw const ServerException(
        code: NotificationConstants.unregisterErrorCode,
        message: 'Could not unregister push token',
      );
    } catch (_) {
      throw const ServerException(
        code: NotificationConstants.unregisterErrorCode,
        message: 'Could not unregister push token',
      );
    }
  }
}
