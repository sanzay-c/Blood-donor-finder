import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:supabase_flutter/supabase_flutter.dart';

app_exceptions.AppException mapPostgrestException(
  PostgrestException exception,
) {
  final code = (exception.code ?? '').trim();
  final message = exception.message;
  final lower = '$message ${exception.details ?? ''} ${exception.hint ?? ''}'
      .toLowerCase();

  if (code == '42501') {
    return app_exceptions.ServerException(
      code: BackendErrorCode.notAllowed,
      message: message,
    );
  }
  final normalized = message.trim().toLowerCase();
  for (final known in BackendErrorCode.all) {
    if (normalized == known ||
        normalized.startsWith('$known ') ||
        normalized.startsWith('$known:')) {
      return app_exceptions.ServerException(code: known, message: message);
    }
  }
  if (_isNetworkText(lower)) {
    return app_exceptions.NetworkException(message);
  }
  if (code == 'PGRST301' ||
      code == 'PGRST302' ||
      lower.contains('jwt expired') ||
      lower.contains('not authenticated')) {
    return app_exceptions.ServerException(
      code: BackendErrorCode.notAuthenticated,
      message: message,
    );
  }
  return app_exceptions.ServerException(
    code: code.isEmpty ? 'server_error' : code,
    message: message,
  );
}

bool _isNetworkText(String lower) {
  return lower.contains('socket') ||
      lower.contains('network') ||
      lower.contains('connection') ||
      lower.contains('failed host') ||
      lower.contains('timeout') ||
      lower.contains('clientexception');
}
