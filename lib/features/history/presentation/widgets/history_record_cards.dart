import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One confirmed donation row.
class HistoryDonationCard extends StatelessWidget {
  const HistoryDonationCard({required this.donation, super.key});

  final DonationRecord donation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BloodGroupBadge(bloodGroup: donation.patientBloodGroup),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    donation.hospitalName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    l10n.historyDonatedOn(
                      formatLocalDate(context, donation.donatedOn),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One accepted donor response still waiting for requester confirmation.
class HistoryPendingCard extends StatelessWidget {
  const HistoryPendingCard({
    required this.request,
    required this.onTap,
    super.key,
  });

  final IncomingRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final neededBy = l10n.historyPendingNeededBy(
      formatLocalDateTime(context, request.neededBy),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BloodGroupBadge(bloodGroup: request.patientBloodGroup),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.hospitalName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      '${l10n.requestUnitsValue(request.units)} • $neededBy',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      l10n.historyPendingBody,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.chevron_right_rounded,
                size: 22.r,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
