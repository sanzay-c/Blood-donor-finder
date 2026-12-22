import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_current_map_location.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/location_picker_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetCurrentMapLocation extends Mock implements GetCurrentMapLocation {}

class MockOpenSettings extends Mock implements OpenSettings {}

void main() {
  late MockGetCurrentMapLocation getCurrentMapLocation;
  late MockOpenSettings openSettings;

  const kathmandu = GeoPoint(latitude: 27.7172, longitude: 85.324);
  const other = GeoPoint(latitude: 27.67, longitude: 85.32);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const OpenSettingsParams(LocationSettingsTarget.app));
  });

  setUp(() {
    getCurrentMapLocation = MockGetCurrentMapLocation();
    openSettings = MockOpenSettings();
  });

  LocationPickerCubit buildCubit() =>
      LocationPickerCubit(getCurrentMapLocation, openSettings);

  test('starts idle without a selected point', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    expect(cubit.state.status, LocationPickerStatus.idle);
    expect(cubit.state.selected, isNull);
    expect(cubit.state.isLocating, isFalse);
    expect(cubit.state.hasIssue, isFalse);
  });

  test('setInitial and setSelected store the point', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    cubit.setInitial(kathmandu);
    expect(cubit.state.selected, kathmandu);
    expect(cubit.state.status, LocationPickerStatus.idle);

    cubit.setSelected(other);
    expect(cubit.state.selected, other);
    expect(cubit.state.status, LocationPickerStatus.idle);
  });

  test('locate emits locating then stores the current point', () async {
    when(
      () => getCurrentMapLocation(any()),
    ).thenAnswer((_) async => const Right<Failure, GeoPoint>(kathmandu));
    final cubit = buildCubit();
    addTearDown(cubit.close);
    final states = <LocationPickerState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    await cubit.locate();
    await pumpEventQueue();

    expect(states, const [
      LocationPickerState(status: LocationPickerStatus.locating),
      LocationPickerState(selected: kathmandu),
    ]);
    expect(cubit.state.selected, kathmandu);
    expect(cubit.state.status, LocationPickerStatus.idle);
    expect(cubit.state.hasIssue, isFalse);
    verify(() => getCurrentMapLocation(any())).called(1);
  });

  test('locate maps each location failure reason to a status', () async {
    const cases = {
      LocationFailureReason.servicesDisabled:
          LocationPickerStatus.servicesDisabled,
      LocationFailureReason.permissionDenied:
          LocationPickerStatus.permissionDenied,
      LocationFailureReason.permissionDeniedForever:
          LocationPickerStatus.permissionDeniedForever,
      LocationFailureReason.unavailable: LocationPickerStatus.unavailable,
    };

    for (final entry in cases.entries) {
      when(() => getCurrentMapLocation(any())).thenAnswer(
        (_) async => Left<Failure, GeoPoint>(LocationFailure(entry.key)),
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);
      cubit.setInitial(other);

      await cubit.locate();

      expect(cubit.state.status, entry.value, reason: entry.key.name);
      expect(cubit.state.hasIssue, isTrue);
      expect(cubit.state.isLocating, isFalse);
      expect(cubit.state.selected, other);
    }
  });

  test('locate reports unavailable for non-location failures', () async {
    when(
      () => getCurrentMapLocation(any()),
    ).thenAnswer((_) async => const Left<Failure, GeoPoint>(NetworkFailure()));
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.locate();

    expect(cubit.state.status, LocationPickerStatus.unavailable);
    expect(cubit.state.hasIssue, isTrue);
  });

  test('ignores locate requests while one is already running', () async {
    final completer = Completer<Either<Failure, GeoPoint>>();
    when(
      () => getCurrentMapLocation(any()),
    ).thenAnswer((_) => completer.future);
    final cubit = buildCubit();
    addTearDown(cubit.close);

    final first = cubit.locate();
    expect(cubit.state.isLocating, isTrue);
    await cubit.locate();

    verify(() => getCurrentMapLocation(any())).called(1);
    expect(cubit.state.isLocating, isTrue);

    completer.complete(const Right<Failure, GeoPoint>(kathmandu));
    await first;

    expect(cubit.state.selected, kathmandu);
    expect(cubit.state.isLocating, isFalse);
  });

  test('a retry after a failure can succeed', () async {
    when(() => getCurrentMapLocation(any())).thenAnswer(
      (_) async => const Left<Failure, GeoPoint>(
        LocationFailure(LocationFailureReason.servicesDisabled),
      ),
    );
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.locate();
    expect(cubit.state.status, LocationPickerStatus.servicesDisabled);

    when(
      () => getCurrentMapLocation(any()),
    ).thenAnswer((_) async => const Right<Failure, GeoPoint>(kathmandu));

    await cubit.locate();

    expect(cubit.state.status, LocationPickerStatus.idle);
    expect(cubit.state.selected, kathmandu);
    expect(cubit.state.hasIssue, isFalse);
  });

  test('does not emit after being closed while locating', () async {
    final completer = Completer<Either<Failure, GeoPoint>>();
    when(
      () => getCurrentMapLocation(any()),
    ).thenAnswer((_) => completer.future);
    final cubit = buildCubit();

    final first = cubit.locate();
    await cubit.close();
    completer.complete(const Right<Failure, GeoPoint>(kathmandu));
    await first;

    expect(cubit.isClosed, isTrue);
  });

  test('openSettings delegates the requested settings target', () async {
    when(() => openSettings(any())).thenAnswer((_) async => const Right(unit));
    final cubit = buildCubit();
    addTearDown(cubit.close);

    for (final target in LocationSettingsTarget.values) {
      await cubit.openSettings(target);

      verify(() => openSettings(OpenSettingsParams(target))).called(1);
    }
  });
}
