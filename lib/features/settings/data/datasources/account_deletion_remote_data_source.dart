import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart' as app_exceptions;
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AccountDeletionRemoteDataSource {
  Future<void> deleteAccount();
}

@LazySingleton(as: AccountDeletionRemoteDataSource)
class SupabaseAccountDeletionRemoteDataSource
    implements AccountDeletionRemoteDataSource {
  const SupabaseAccountDeletionRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<void> deleteAccount() async {
    try {
      final response = await _client.functions.invoke('delete-account');
      if (response.status == 200) {
        final data = response.data;
        if (data is Map && data['ok'] == false) {
          throw const app_exceptions.ServerException(
            code: BackendErrorCode.deleteAccountFailed,
            message: 'Account deletion failed',
          );
        }
        return;
      }
      if (response.status == 401) {
        throw const app_exceptions.AuthException(
          'Session expired',
          BackendErrorCode.notAuthenticated,
        );
      }
      throw const app_exceptions.ServerException(
        code: BackendErrorCode.deleteAccountFailed,
        message: 'Account deletion failed',
      );
    } on FunctionsHttpException catch (e) {
      if (e.status == 401) {
        throw const app_exceptions.AuthException(
          'Session expired',
          BackendErrorCode.notAuthenticated,
        );
      }
      throw const app_exceptions.ServerException(
        code: BackendErrorCode.deleteAccountFailed,
        message: 'Account deletion failed',
      );
    } on FunctionsFetchException {
      throw const app_exceptions.NetworkException('Network connection failed');
    } on FunctionsRelayException {
      throw const app_exceptions.NetworkException('Network connection failed');
    } on FunctionException catch (e) {
      if (e.status == 401) {
        throw const app_exceptions.AuthException(
          'Session expired',
          BackendErrorCode.notAuthenticated,
        );
      }
      if (e.status == 0) {
        throw const app_exceptions.NetworkException('Network connection failed');
      }
      throw const app_exceptions.ServerException(
        code: BackendErrorCode.deleteAccountFailed,
        message: 'Account deletion failed',
      );
    } on AuthException {
      throw const app_exceptions.AuthException(
        'Session expired',
        BackendErrorCode.notAuthenticated,
      );
    } on app_exceptions.AuthException {
      throw const app_exceptions.AuthException(
        'Session expired',
        BackendErrorCode.notAuthenticated,
      );
    } on app_exceptions.AppException {
      rethrow;
    } catch (_) {
      throw const app_exceptions.ServerException(
        code: BackendErrorCode.deleteAccountFailed,
        message: 'Account deletion failed',
      );
    }
  }
}
