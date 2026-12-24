import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_donors_section.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_summary_card.dart';
import 'package:blood_donor_finder/features/safety/presentation/widgets/safety_menu.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

MatchSummary _match(String id, MatchStatus status) {
  return MatchSummary(
    id: id,
    status: status,
    notifiedAt: DateTime(2026, 12, 22, 9),
    respondedAt: status == MatchStatus.notified
        ? null
        : DateTime(2026, 12, 22, 9, 15),
  );
}

void main() {
  testWidgets('shows mark action only for accepted matches on open request', (
    tester,
  ) async {
    String? contacted;
    MatchSummary? marked;

    await tester.pumpWidget(
      _testApp(
        Scaffold(
          body: ListView(
            children: [
              RequestDonorsSection(
                donors: [
                  _match('m1', MatchStatus.accepted),
                  _match('m2', MatchStatus.donated),
                  _match('m3', MatchStatus.declined),
                  _match('m4', MatchStatus.notified),
                ],
                now: DateTime(2026, 12, 22, 10),
                onContact: (id) => contacted = id,
                requestIsOpen: true,
                isMarkingDonation: false,
                markingMatchId: null,
                onMarkDonated: (match) => marked = match,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Donor 1'), findsOneWidget);
    expect(find.text('Donor 2'), findsOneWidget);
    expect(find.text('Donor 3'), findsNothing);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Donated'), findsOneWidget);
    expect(find.text('Mark as donated'), findsOneWidget);
    expect(find.byType(SafetyMenu), findsNWidgets(2));

    await tester.tap(find.text('Contact').first);
    expect(contacted, 'm1');

    await tester.tap(find.text('Mark as donated'));
    expect(marked?.id, 'm1');
  });

  testWidgets('disables mark actions while a donation is submitting', (
    tester,
  ) async {
    var markCalls = 0;

    await tester.pumpWidget(
      _testApp(
        Scaffold(
          body: ListView(
            children: [
              RequestDonorsSection(
                donors: [
                  _match('m1', MatchStatus.accepted),
                  _match('m2', MatchStatus.accepted),
                ],
                now: DateTime(2026, 12, 22, 10),
                onContact: (_) {},
                requestIsOpen: true,
                isMarkingDonation: true,
                markingMatchId: 'm1',
                onMarkDonated: (_) => markCalls++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Marking as donated…'), findsOneWidget);
    expect(find.text('Mark as donated'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    final buttons = tester
        .widgetList<FilledButton>(find.byType(FilledButton))
        .toList();
    expect(buttons, hasLength(2));
    expect(buttons.every((button) => button.onPressed == null), isTrue);

    await tester.tap(find.text('Mark as donated'), warnIfMissed: false);
    expect(markCalls, 0);
  });

  testWidgets('hides mark actions when request is closed', (tester) async {
    await tester.pumpWidget(
      _testApp(
        Scaffold(
          body: ListView(
            children: [
              RequestDonorsSection(
                donors: [_match('m1', MatchStatus.accepted)],
                now: DateTime(2026, 12, 22, 10),
                onContact: (_) {},
                requestIsOpen: false,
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
    expect(find.text('Mark as donated'), findsNothing);
  });

  testWidgets('summary card supports a separate footer action', (tester) async {
    var taps = 0;
    var actions = 0;

    await tester.pumpWidget(
      _testApp(
        Scaffold(
          body: RequestSummaryCard(
            request: RequestSummary(
              id: 'req-1',
              patientBloodGroup: BloodGroup.oPositive,
              units: 2,
              hospitalName: 'Bir Hospital',
              urgency: RequestUrgency.urgent,
              neededBy: DateTime(2026, 12, 23, 12),
              status: RequestStatus.fulfilled,
              createdAt: DateTime(2026, 12, 22, 9),
              closedAt: DateTime(2026, 12, 22, 15),
              expiresAt: DateTime(2026, 12, 23, 9),
              acceptedCount: 2,
              donatedCount: 2,
            ),
            onTap: () => taps++,
            actionLabel: 'Create similar request',
            actionIcon: Icons.add_circle_outline_rounded,
            onAction: () => actions++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bir Hospital'), findsOneWidget);
    expect(find.text('Create similar request'), findsOneWidget);

    await tester.tap(find.text('Create similar request'));
    expect(actions, 1);
    expect(taps, 0);

    await tester.tap(find.text('Bir Hospital'));
    expect(taps, 1);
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
