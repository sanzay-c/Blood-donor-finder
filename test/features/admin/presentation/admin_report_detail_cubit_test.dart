import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/get_admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/update_admin_report.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_report_detail_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetAdminReport extends Mock implements GetAdminReport {}

class _MockUpdateAdminReport extends Mock implements UpdateAdminReport {}

void main() {
  setUpAll(() {
    registerFallbackValue(const AdminReportIdParams(reportId: 'report-1'));
    registerFallbackValue(
      const UpdateAdminReportParams(
        reportId: 'report-1',
        status: AdminReportStatus.open,
      ),
    );
  });

  test('rejects report notes over 500 characters without updating', () async {
    final getReport = _MockGetAdminReport();
    final updateReport = _MockUpdateAdminReport();
    when(() => getReport(any())).thenAnswer(
      (_) async => const Right(
        AdminReport(
          id: 'report-1',
          reason: 'spam',
          status: AdminReportStatus.open,
        ),
      ),
    );

    final cubit = AdminReportDetailCubit(
      getReport,
      updateReport,
      reportId: 'report-1',
    );
    await cubit.load();

    final updated = await cubit.update(
      status: AdminReportStatus.reviewed,
      note: 'x' * 501,
    );

    expect(updated, isFalse);
    expect(cubit.state.actionFailureCode, 'note_too_long');
    verifyNever(() => updateReport(any()));
  });

  test('updates a report with a note at 500 characters', () async {
    final getReport = _MockGetAdminReport();
    final updateReport = _MockUpdateAdminReport();
    when(() => getReport(any())).thenAnswer(
      (_) async => const Right(
        AdminReport(
          id: 'report-1',
          reason: 'spam',
          status: AdminReportStatus.open,
        ),
      ),
    );
    when(() => updateReport(any())).thenAnswer((_) async => const Right(unit));

    final cubit = AdminReportDetailCubit(
      getReport,
      updateReport,
      reportId: 'report-1',
    );
    await cubit.load();

    final updated = await cubit.update(
      status: AdminReportStatus.reviewed,
      note: 'x' * 500,
    );

    expect(updated, isTrue);
    expect(cubit.state.report?.status, AdminReportStatus.reviewed);
  });
}
