import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact card summarizing one of the signed-in user's requests.
class RequestSummaryCard extends StatelessWidget {
  const RequestSummaryCard({
    required this.request,
    required this.onTap,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    super.key,
  });

  final RequestSummary request;
  final VoidCallback onTap;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final createdText = l10n.myRequestsCreatedOn(
      formatLocalDate(context, request.createdAt),
    );
    final hasAction = actionLabel != null && onAction != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BloodGroupBadge(bloodGroup: request.patientBloodGroup),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                request.hospitalName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            RequestStatusChip(status: request.status),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          '${l10n.requestUnitsValue(request.units)} • $createdText',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (request.isOpen) ...[
                          SizedBox(height: 6.h),
                          Text(
                            l10n.myRequestsAcceptedOfNeeded(
                              request.acceptedForUnits,
                              request.units,
                            ),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (hasAction) ...[
                SizedBox(height: 12.h),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: onAction,
                    icon: Icon(actionIcon ?? Icons.add_circle_outline_rounded),
                    label: Text(actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
