import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/list_my_blocks.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/unblock_user.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum BlockedUsersStatus { initial, loading, ready, empty, offline, failure }

class BlockedUsersState extends Equatable {
  const BlockedUsersState({
    this.status = BlockedUsersStatus.initial,
    this.items = const [],
    this.failure,
    this.isRefreshing = false,
    this.unblockingId,
    this.actionFailure,
  });

  final BlockedUsersStatus status;
  final List<BlockedUser> items;
  final Failure? failure;
  final bool isRefreshing;
  final String? unblockingId;
  final Failure? actionFailure;

  BlockedUsersState copyWith({
    BlockedUsersStatus? status,
    List<BlockedUser>? items,
    Object? failure = _unset,
    bool? isRefreshing,
    Object? unblockingId = _unset,
    Object? actionFailure = _unset,
  }) {
    return BlockedUsersState(
      status: status ?? this.status,
      items: items ?? this.items,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      unblockingId: identical(unblockingId, _unset)
          ? this.unblockingId
          : unblockingId as String?,
      actionFailure: identical(actionFailure, _unset)
          ? this.actionFailure
          : actionFailure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    failure,
    isRefreshing,
    unblockingId,
    actionFailure,
  ];
}

const Object _unset = Object();

@injectable
class BlockedUsersCubit extends Cubit<BlockedUsersState> {
  BlockedUsersCubit(this._listMyBlocks, this._unblockUser)
    : super(const BlockedUsersState());

  final ListMyBlocks _listMyBlocks;
  final UnblockUser _unblockUser;
  int _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    emit(const BlockedUsersState(status: BlockedUsersStatus.loading));
    final result = await _listMyBlocks(const NoParams());
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        BlockedUsersState(
          status: failure is NetworkFailure
              ? BlockedUsersStatus.offline
              : BlockedUsersStatus.failure,
          failure: failure,
        ),
      ),
      (users) => emit(_stateForUsers(users)),
    );
  }

  Future<void> refresh() async {
    if (state.status == BlockedUsersStatus.loading ||
        state.isRefreshing ||
        state.unblockingId != null) {
      return;
    }
    final generation = ++_generation;
    emit(state.copyWith(isRefreshing: true));
    final result = await _listMyBlocks(const NoParams());
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) {
        final hasItems = state.items.isNotEmpty;
        emit(
          state.copyWith(
            status: hasItems
                ? state.status
                : failure is NetworkFailure
                ? BlockedUsersStatus.offline
                : BlockedUsersStatus.failure,
            failure: hasItems ? state.failure : failure,
            isRefreshing: false,
            actionFailure: failure,
          ),
        );
      },
      (users) => emit(
        _stateForUsers(
          users,
        ).copyWith(isRefreshing: false, actionFailure: null),
      ),
    );
  }

  Future<bool> unblock(String blockedId) async {
    final id = blockedId.trim();
    if (id.isEmpty || state.unblockingId != null) {
      return false;
    }
    final generation = _generation;
    emit(state.copyWith(unblockingId: id, actionFailure: null));
    final result = await _unblockUser(id);
    if (isClosed || generation != _generation) {
      return false;
    }
    return result.fold(
      (failure) {
        emit(state.copyWith(unblockingId: null, actionFailure: failure));
        return false;
      },
      (_) {
        final updated = state.items
            .where((user) => user.blockedId != id)
            .toList(growable: false);
        emit(
          state.copyWith(
            items: List.unmodifiable(updated),
            status: updated.isEmpty
                ? BlockedUsersStatus.empty
                : BlockedUsersStatus.ready,
            unblockingId: null,
            actionFailure: null,
            failure: null,
          ),
        );
        return true;
      },
    );
  }

  void clearActionFailure() {
    if (state.actionFailure != null && !isClosed) {
      emit(state.copyWith(actionFailure: null));
    }
  }

  BlockedUsersState _stateForUsers(List<BlockedUser> users) {
    final immutable = List<BlockedUser>.unmodifiable(users);
    return BlockedUsersState(
      status: immutable.isEmpty
          ? BlockedUsersStatus.empty
          : BlockedUsersStatus.ready,
      items: immutable,
    );
  }
}
