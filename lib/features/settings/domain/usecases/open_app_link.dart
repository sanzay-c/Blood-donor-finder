import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/settings/domain/constants/app_links.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

final class OpenAppLinkParams extends Equatable {
  const OpenAppLinkParams({required this.target});

  final AppLinkTarget target;

  @override
  List<Object?> get props => [target];
}

@injectable
class OpenAppLink implements UseCase<Unit, OpenAppLinkParams> {
  const OpenAppLink(this._launcher);

  final ExternalLinkLauncher _launcher;

  @override
  Future<Either<Failure, Unit>> call(OpenAppLinkParams params) async {
    try {
      final opened = await _launcher.launch(AppLinks.uriFor(params.target));
      if (!opened) {
        return const Left(
          ServerFailure(
            code: BackendErrorCode.linkOpenFailed,
            message: 'Could not open link',
          ),
        );
      }
      return const Right(unit);
    } catch (_) {
      return const Left(
        ServerFailure(
          code: BackendErrorCode.linkOpenFailed,
          message: 'Could not open link',
        ),
      );
    }
  }
}
