import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/splash/domain/usecases/save_onboarding_seen.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Immutable state for the onboarding PageView flow.
class OnboardingState extends Equatable {
  const OnboardingState({
    this.pageIndex = 0,
    this.isSaving = false,
    this.completed = false,
    this.hasError = false,
  });

  final int pageIndex;
  final bool isSaving;
  final bool completed;
  final bool hasError;

  bool get isLastPage => pageIndex == OnboardingCubit.slideCount - 1;

  OnboardingState copyWith({
    int? pageIndex,
    bool? isSaving,
    bool? completed,
    bool? hasError,
  }) {
    return OnboardingState(
      pageIndex: pageIndex ?? this.pageIndex,
      isSaving: isSaving ?? this.isSaving,
      completed: completed ?? this.completed,
      hasError: hasError ?? this.hasError,
    );
  }

  @override
  List<Object?> get props => [pageIndex, isSaving, completed, hasError];
}

/// Controls onboarding slides and persists completion (Skip or Get started).
@injectable
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._saveOnboardingSeen) : super(const OnboardingState());

  static const int slideCount = 3;

  final SaveOnboardingSeen _saveOnboardingSeen;

  void next() => pageChanged(state.pageIndex + 1);

  void previous() => pageChanged(state.pageIndex - 1);

  void pageChanged(int index) {
    final clamped = index.clamp(0, slideCount - 1);
    if (clamped == state.pageIndex) {
      return;
    }
    emit(state.copyWith(pageIndex: clamped, hasError: false));
  }

  Future<void> skip() => _complete();

  Future<void> getStarted() => _complete();

  Future<void> _complete() async {
    if (state.isSaving || state.completed) {
      return;
    }
    emit(state.copyWith(isSaving: true, hasError: false));
    final result = await _saveOnboardingSeen(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (_) => emit(state.copyWith(isSaving: false, hasError: true)),
      (_) => emit(state.copyWith(isSaving: false, completed: true)),
    );
  }
}
