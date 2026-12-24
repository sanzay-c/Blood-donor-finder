import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/block_user_for_match.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum BlockStatus { idle, blocking, success, failure }

class BlockState extends Equatable {
  const BlockState({this.status = BlockStatus.idle, this.failure});

  final BlockStatus status;
  final Failure? failure;

  bool get isBlocking => status == BlockStatus.blocking;
  bool get isBlocked => status == BlockStatus.success;

  @override
  List<Object?> get props => [status, failure];
}

@injectable
class BlockCubit extends Cubit<BlockState> {
  BlockCubit(this._blockUserForMatch) : super(const BlockState());

  final BlockUserForMatch _blockUserForMatch;

  Future<bool> block(String matchId) async {
    if (state.status == BlockStatus.blocking ||
        state.status == BlockStatus.success) {
      return false;
    }
    emit(const BlockState(status: BlockStatus.blocking));
    final result = await _blockUserForMatch(matchId);
    if (isClosed) {
      return false;
    }
    return result.fold(
      (failure) {
        emit(BlockState(status: BlockStatus.failure, failure: failure));
        return false;
      },
      (_) {
        emit(const BlockState(status: BlockStatus.success));
        return true;
      },
    );
  }

  void clearFailure() {
    if (state.status == BlockStatus.failure && !isClosed) {
      emit(const BlockState());
    }
  }
}
