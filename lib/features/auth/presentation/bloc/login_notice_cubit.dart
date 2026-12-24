import 'package:blood_donor_finder/features/settings/domain/usecases/consume_account_deleted_notice.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class LoginNoticeCubit extends Cubit<bool> {
  LoginNoticeCubit(this._consumeNotice) : super(false);

  final ConsumeAccountDeletedNotice _consumeNotice;

  Future<void> load() async {
    final result = await _consumeNotice();
    if (isClosed) {
      return;
    }
    emit(result.fold((_) => false, (show) => show));
  }
}
