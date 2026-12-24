import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class SafetyRepository {
  Future<Either<Failure, Unit>> reportMatch({
    required String matchId,
    required ReportReason reason,
    String? details,
    required bool block,
  });

  Future<Either<Failure, Unit>> blockUserForMatch(String matchId);

  Future<Either<Failure, List<BlockedUser>>> listMyBlocks();

  Future<Either<Failure, Unit>> unblockUser(String blockedId);
}
