import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/splash/domain/usecases/save_language_chosen.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// States for saving the completed language choice step.
sealed class LanguageChoiceState extends Equatable {
  const LanguageChoiceState();

  @override
  List<Object?> get props => const [];
}

final class LanguageChoiceInitial extends LanguageChoiceState {
  const LanguageChoiceInitial();
}

final class LanguageChoiceSaving extends LanguageChoiceState {
  const LanguageChoiceSaving();
}

final class LanguageChoiceSaved extends LanguageChoiceState {
  const LanguageChoiceSaved();
}

final class LanguageChoiceFailure extends LanguageChoiceState {
  const LanguageChoiceFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Persists that the user has chosen a language.
@injectable
class LanguageChoiceCubit extends Cubit<LanguageChoiceState> {
  LanguageChoiceCubit(this._saveLanguageChosen)
      : super(const LanguageChoiceInitial());

  final SaveLanguageChosen _saveLanguageChosen;

  Future<void> save() async {
    if (state is LanguageChoiceSaving || state is LanguageChoiceSaved) {
      return;
    }
    emit(const LanguageChoiceSaving());
    final result = await _saveLanguageChosen(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(LanguageChoiceFailure(failure)),
      (_) => emit(const LanguageChoiceSaved()),
    );
  }
}
