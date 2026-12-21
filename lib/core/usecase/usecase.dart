import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// Base contract for single-action domain use cases.
abstract interface class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// Marker parameter class for use cases that take no arguments.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
