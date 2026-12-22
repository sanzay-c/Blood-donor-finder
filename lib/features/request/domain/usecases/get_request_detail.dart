import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_current_user.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Loads a request only when it belongs to the signed-in owner.
@injectable
class GetRequestDetail implements UseCase<RequestDetail, String> {
  const GetRequestDetail(this._repository, this._getCurrentUser);

  final RequestRepository _repository;
  final GetCurrentUser _getCurrentUser;

  @override
  Future<Either<Failure, RequestDetail>> call(String requestId) async {
    final id = requestId.trim();
    if (id.isEmpty) {
      return const Left<Failure, RequestDetail>(
        ServerFailure(
          code: BackendErrorCode.requestNotFound,
          message: 'Request not found',
        ),
      );
    }

    final userResult = await _getCurrentUser(const NoParams());
    return userResult.fold((failure) => Left<Failure, RequestDetail>(failure), (
      user,
    ) async {
      if (user == null) {
        return const Left<Failure, RequestDetail>(
          AuthFailure('Not authenticated', BackendErrorCode.notAuthenticated),
        );
      }
      final detailResult = await _repository.getRequestDetail(id);
      return detailResult.fold(
        (failure) => Left<Failure, RequestDetail>(failure),
        (detail) {
          if (detail.requesterId != user.id) {
            return const Left<Failure, RequestDetail>(
              ServerFailure(
                code: BackendErrorCode.requestNotFound,
                message: 'Request not found',
              ),
            );
          }
          return Right<Failure, RequestDetail>(detail);
        },
      );
    });
  }
}
