import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/phone_action_launcher.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_contact.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/contact_cubit.dart';
import 'package:blood_donor_finder/features/incoming/presentation/widgets/contact_widgets.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_donors_section.dart';
import 'package:blood_donor_finder/features/safety/presentation/widgets/safety_menu.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../incoming_test_helpers.dart';

class MockGetContact extends Mock implements GetContact {}

void main() {
  testWidgets('requester sheet shows an accepted donor contact', (
    tester,
  ) async {
    final getContact = MockGetContact();
    when(() => getContact('match-1')).thenAnswer(
      (_) async => const Right(
        ContactInfo(fullName: 'Asha Rai', phone: '+9779812345678'),
      ),
    );
    final cubit = ContactCubit(getContact, _NoPhoneActions());

    await tester.pumpWidget(
      _testApp(
        BlocProvider<ContactCubit>.value(
          value: cubit..load('match-1'),
          child: const Scaffold(
            body: RequesterContactSheet(matchId: 'match-1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Asha Rai'), findsOneWidget);
    expect(find.text('+9779812345678'), findsOneWidget);
    expect(
      find.text('Please confirm with the donor and the hospital.'),
      findsOneWidget,
    );
    expect(find.byType(SafetyMenu), findsOneWidget);
    await cubit.close();
  });

  testWidgets('requester sheet reports unavailable contact access', (
    tester,
  ) async {
    final getContact = MockGetContact();
    when(() => getContact('match-1')).thenAnswer(
      (_) async => const Left(
        ServerFailure(code: 'not_allowed', message: 'not_allowed'),
      ),
    );
    final cubit = ContactCubit(getContact, _NoPhoneActions());

    await tester.pumpWidget(
      _testApp(
        BlocProvider<ContactCubit>.value(
          value: cubit..load('match-1'),
          child: const Scaffold(
            body: RequesterContactSheet(matchId: 'match-1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contact is no longer available.'), findsOneWidget);
    expect(find.text('+9779812345678'), findsNothing);
    await cubit.close();
  });

  testWidgets('requester list hides declined matches and contacts accepted', (
    tester,
  ) async {
    String? contactedMatch;
    await tester.pumpWidget(
      _testApp(
        Scaffold(
          body: ListView(
            children: [
              RequestDonorsSection(
                donors: [
                  matchSummary(id: 'match-1', status: MatchStatus.accepted),
                  matchSummary(id: 'match-2', status: MatchStatus.declined),
                ],
                now: DateTime(2026, 12, 22, 10),
                onContact: (id) => contactedMatch = id,
                requestIsOpen: true,
                isMarkingDonation: false,
                markingMatchId: null,
                onMarkDonated: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Donor 1'), findsOneWidget);
    expect(find.text('Donor 2'), findsNothing);
    await tester.tap(find.text('Contact'));
    expect(contactedMatch, 'match-1');
  });
}

Widget _testApp(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

class _NoPhoneActions implements PhoneActionLauncher {
  @override
  Future<bool> callPhone(String phone) async => false;

  @override
  Future<bool> sendSms(String phone) async => false;
}
