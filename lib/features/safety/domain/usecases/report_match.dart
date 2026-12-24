import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:blood_donor_finder/features/safety/domain/repositories/safety_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

final class ReportMatchParams extends Equatable {
  const ReportMatchParams({
    required this.matchId,
    required this.reason,
    this.details,
    this.block = false,
  });

  final String matchId;
  final ReportReason reason;
  final String? details;
  final bool block;

  @override
  List<Object?> get props => [matchId, reason, details, block];
}

@injectable
class ReportMatch implements UseCase<Unit, ReportMatchParams> {
  const ReportMatch(this._repository);

  static const int maxDetailsLength = 500;

  final SafetyRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ReportMatchParams params) {
    final matchId = params.matchId.trim();
    if (matchId.isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Match is unavailable', 'not_allowed')),
      );
    }
    final details = params.details?.trim();
    if (details != null && details.runes.length > maxDetailsLength) {
      return Future.value(
        const Left(
          ValidationFailure('Report details are too long', 'details_too_long'),
        ),
      );
    }
    return _repository.reportMatch(
      matchId: matchId,
      reason: params.reason,
      details: details == null || details.isEmpty ? null : details,
      block: params.block,
    );
  }
}
