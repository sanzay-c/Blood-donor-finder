import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class IncomingRepository {
  Future<Either<Failure, IncomingPageResult>> listIncomingRequests({
    required IncomingFilter filter,
    required int limit,
    required int offset,
  });

  Future<Either<Failure, IncomingRequest>> getIncomingRequest(String matchId);

  Future<Either<Failure, Unit>> respondToRequest({
    required String matchId,
    required bool accept,
  });

  Future<Either<Failure, Unit>> withdrawAcceptance(String matchId);

  Future<Either<Failure, ContactInfo>> getContact(String matchId);
}
