import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_code.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/phone_action_launcher.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_contact.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum ContactStatus { idle, loading, ready, unavailable, failure, offline }

class ContactState extends Equatable {
  const ContactState({
    this.status = ContactStatus.idle,
    this.contact,
    this.failureCode,
  });

  final ContactStatus status;
  final ContactInfo? contact;
  final String? failureCode;

  ContactState copyWith({
    ContactStatus? status,
    Object? contact = _unset,
    Object? failureCode = _unset,
  }) {
    return ContactState(
      status: status ?? this.status,
      contact: identical(contact, _unset)
          ? this.contact
          : contact as ContactInfo?,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
    );
  }

  @override
  List<Object?> get props => [status, contact, failureCode];
}

const Object _unset = Object();

@injectable
class ContactCubit extends Cubit<ContactState> {
  ContactCubit(this._getContact, this._phoneActionLauncher)
    : super(const ContactState());

  final GetContact _getContact;
  final PhoneActionLauncher _phoneActionLauncher;
  int _generation = 0;

  Future<void> load(String matchId) async {
    final generation = ++_generation;
    emit(const ContactState(status: ContactStatus.loading));
    final result = await _getContact(matchId);
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) {
        final code = failureCode(failure);
        emit(
          ContactState(
            status: code == BackendErrorCode.notAllowed
                ? ContactStatus.unavailable
                : failure is NetworkFailure
                ? ContactStatus.offline
                : ContactStatus.failure,
            failureCode: code,
          ),
        );
      },
      (contact) =>
          emit(ContactState(status: ContactStatus.ready, contact: contact)),
    );
  }

  Future<bool> call() async {
    final phone = state.contact?.phone;
    if (phone == null) {
      return false;
    }
    return _phoneActionLauncher.callPhone(phone);
  }

  Future<bool> sendSms() async {
    final phone = state.contact?.phone;
    if (phone == null) {
      return false;
    }
    return _phoneActionLauncher.sendSms(phone);
  }

  Future<bool> copyNumber() async {
    final phone = state.contact?.phone;
    if (phone == null) {
      return false;
    }
    await Clipboard.setData(ClipboardData(text: phone));
    return true;
  }

  void clear() {
    _generation++;
    if (!isClosed) {
      emit(const ContactState());
    }
  }

  @override
  Future<void> close() async {
    clear();
    return super.close();
  }
}
