import 'package:bloc_test/bloc_test.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_my_profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/save_my_profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/update_password.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/profile_completion_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetMyProfile extends Mock implements GetMyProfile {}

class MockSaveMyProfile extends Mock implements SaveMyProfile {}

class MockUpdatePassword extends Mock implements UpdatePassword {}

void main() {
  late MockGetMyProfile getMyProfile;
  late MockSaveMyProfile saveMyProfile;
  late MockUpdatePassword updatePassword;

  const existingProfile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
  );
  const savedProfile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SaveMyProfileParams(fullName: '', phone: ''));
    registerFallbackValue(const UpdatePasswordParams(password: ''));
  });

  setUp(() {
    getMyProfile = MockGetMyProfile();
    saveMyProfile = MockSaveMyProfile();
    updatePassword = MockUpdatePassword();
  });

  ProfileCompletionCubit buildCubit() =>
      ProfileCompletionCubit(getMyProfile, saveMyProfile, updatePassword);

  group('load', () {
    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'prefills the form from the loaded profile',
      setUp: () {
        when(
          () => getMyProfile(any()),
        ).thenAnswer((_) async => const Right(existingProfile));
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileCompletionState(),
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: 'Asha Rai',
          phoneLocal: '9812345678',
          profile: existingProfile,
        ),
      ],
    );

    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'emits loadFailure with a code when loading fails',
      setUp: () {
        when(
          () => getMyProfile(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileCompletionState(),
        ProfileCompletionState(
          status: ProfileCompletionStatus.loadFailure,
          failureCode: BackendErrorCode.networkError,
        ),
      ],
    );

    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'leaves an invalid stored phone empty',
      setUp: () {
        when(() => getMyProfile(any())).thenAnswer(
          (_) async => const Right(
            Profile(id: 'user-1', fullName: 'Asha Rai', phone: '+15551234567'),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileCompletionState(),
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: 'Asha Rai',
          phoneLocal: '',
          profile: Profile(
            id: 'user-1',
            fullName: 'Asha Rai',
            phone: '+15551234567',
          ),
        ),
      ],
    );
  });

  group('save', () {
    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'requires a valid password when completing signup',
      build: buildCubit,
      act: (cubit) => cubit.save(
        fullNameInput: 'Asha Rai',
        phoneInput: '9812345678',
        passwordInput: 'short',
        confirmationInput: 'short',
        setPassword: true,
      ),
      expect: () => const [
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: 'Asha Rai',
          phoneLocal: '9812345678',
          passwordErrorCode: BackendErrorCode.passwordTooShort,
        ),
      ],
      verify: (_) {
        verifyNever(() => updatePassword(any()));
        verifyNever(() => saveMyProfile(any()));
      },
    );

    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'validates empty name and malformed phone without saving',
      build: buildCubit,
      act: (cubit) => cubit.save(fullNameInput: '   ', phoneInput: '123'),
      expect: () => const [
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: '',
          phoneLocal: '123',
          fullNameErrorCode: BackendErrorCode.nameRequired,
          phoneLocalErrorCode: BackendErrorCode.phoneInvalid,
        ),
      ],
      verify: (_) {
        verifyNever(() => saveMyProfile(any()));
      },
    );

    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'trims inputs, stores +977 phone, and emits saved',
      setUp: () {
        when(
          () => saveMyProfile(any()),
        ).thenAnswer((_) async => const Right(savedProfile));
      },
      build: buildCubit,
      act: (cubit) =>
          cubit.save(fullNameInput: '  Asha Rai ', phoneInput: ' 9812345678 '),
      expect: () => const [
        ProfileCompletionState(
          status: ProfileCompletionStatus.saving,
          fullName: 'Asha Rai',
          phoneLocal: '9812345678',
        ),
        ProfileCompletionState(
          status: ProfileCompletionStatus.saved,
          fullName: 'Asha Rai',
          phoneLocal: '9812345678',
          profile: savedProfile,
        ),
      ],
      verify: (_) {
        final params =
            verify(() => saveMyProfile(captureAny())).captured.single
                as SaveMyProfileParams;
        expect(params.fullName, 'Asha Rai');
        expect(params.phone, '+9779812345678');
      },
    );

    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'keeps inputs and exposes the failure code when saving fails',
      setUp: () {
        when(() => saveMyProfile(any())).thenAnswer(
          (_) async => const Left(
            ServerFailure(
              code: BackendErrorCode.phoneTaken,
              message: 'duplicate phone',
            ),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) =>
          cubit.save(fullNameInput: 'Asha Rai', phoneInput: '9812345678'),
      expect: () => const [
        ProfileCompletionState(
          status: ProfileCompletionStatus.saving,
          fullName: 'Asha Rai',
          phoneLocal: '9812345678',
        ),
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: 'Asha Rai',
          phoneLocal: '9812345678',
          failureCode: BackendErrorCode.phoneTaken,
        ),
      ],
    );
  });

  group('clearErrors', () {
    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'clears inline and general errors while keeping inputs',
      seed: () => const ProfileCompletionState(
        status: ProfileCompletionStatus.ready,
        fullName: 'Asha Rai',
        phoneLocal: '123',
        fullNameErrorCode: BackendErrorCode.nameRequired,
        phoneLocalErrorCode: BackendErrorCode.phoneInvalid,
        failureCode: BackendErrorCode.networkError,
      ),
      build: buildCubit,
      act: (cubit) => cubit.clearErrors(),
      expect: () => const [
        ProfileCompletionState(
          status: ProfileCompletionStatus.ready,
          fullName: 'Asha Rai',
          phoneLocal: '123',
        ),
      ],
    );

    blocTest<ProfileCompletionCubit, ProfileCompletionState>(
      'does nothing when there are no errors',
      seed: () => const ProfileCompletionState(
        status: ProfileCompletionStatus.ready,
        fullName: 'Asha Rai',
        phoneLocal: '9812345678',
      ),
      build: buildCubit,
      act: (cubit) => cubit.clearErrors(),
      expect: () => const [],
    );
  });
}
