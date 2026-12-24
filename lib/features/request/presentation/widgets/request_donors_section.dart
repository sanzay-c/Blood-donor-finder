import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/presentation/widgets/safety_menu.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Anonymous accepted/donated donor cards without names, phones or locations.
class RequestDonorsSection extends StatelessWidget {
  const RequestDonorsSection({
    required this.donors,
    required this.now,
    required this.onContact,
    required this.requestIsOpen,
    required this.isMarkingDonation,
    required this.markingMatchId,
    required this.onMarkDonated,
    this.onDonorBlocked,
    super.key,
  });

  final List<MatchSummary> donors;
  final DateTime now;
  final ValueChanged<String> onContact;
  final bool requestIsOpen;
  final bool isMarkingDonation;
  final String? markingMatchId;
  final ValueChanged<MatchSummary> onMarkDonated;
  final Future<void> Function(String matchId)? onDonorBlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final visibleDonors = donors
        .where(
          (match) =>
              match.status == MatchStatus.accepted ||
              match.status == MatchStatus.donated,
        )
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.requestDetailDonorsTitle, style: theme.textTheme.titleMedium),
        SizedBox(height: 10.h),
        if (visibleDonors.isEmpty)
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.hourglass_empty_rounded,
                    size: 22.r,
                    color: colors.onSurfaceVariant,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.requestDetailDonorEmptyTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          l10n.requestDetailDonorEmptyBody,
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
          )
        else
          for (var index = 0; index < visibleDonors.length; index++) ...[
            _AnonymousDonorCard(
              index: index + 1,
              match: visibleDonors[index],
              now: now,
              onContact: () => onContact(visibleDonors[index].id),
              canMark:
                  requestIsOpen &&
                  visibleDonors[index].status == MatchStatus.accepted,
              isMarking:
                  isMarkingDonation &&
                  markingMatchId == visibleDonors[index].id,
              markEnabled: !isMarkingDonation,
              onMarkDonated: () => onMarkDonated(visibleDonors[index]),
              onBlocked: () async {
                await onDonorBlocked?.call(visibleDonors[index].id);
              },
            ),
            if (index != visibleDonors.length - 1) SizedBox(height: 10.h),
          ],
      ],
    );
  }
}

class _AnonymousDonorCard extends StatelessWidget {
  const _AnonymousDonorCard({
    required this.index,
    required this.match,
    required this.now,
    required this.onContact,
    required this.canMark,
    required this.isMarking,
    required this.markEnabled,
    required this.onMarkDonated,
    required this.onBlocked,
  });

  final int index;
  final MatchSummary match;
  final DateTime now;
  final VoidCallback onContact;
  final bool canMark;
  final bool isMarking;
  final bool markEnabled;
  final VoidCallback onMarkDonated;
  final Future<void> Function() onBlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final since = match.respondedAt ?? match.notifiedAt;
    final sinceText = _formatTimeSince(l10n, now.difference(since));

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 6.h,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.requestDetailDonorNumber(index),
                            style: theme.textTheme.titleMedium,
                          ),
                          _MatchStatusChip(status: match.status),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        sinceText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onContact,
                      icon: Icon(Icons.call_outlined, size: 18.r),
                      label: Text(l10n.requestDetailContactButton),
                    ),
                    SizedBox(width: 2.w),
                    SafetyMenu(
                      matchId: match.id,
                      role: SafetyRole.requester,
                      onBlocked: onBlocked,
                    ),
                  ],
                ),
              ],
            ),
            if (canMark) ...[
              SizedBox(height: 12.h),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: markEnabled ? onMarkDonated : null,
                  icon: isMarking
                      ? SizedBox(
                          width: 18.r,
                          height: 18.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(Icons.volunteer_activism_outlined, size: 18.r),
                  label: Text(
                    isMarking
                        ? l10n.requestDetailMarkingDonated
                        : l10n.requestDetailMarkDonated,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTimeSince(AppLocalizations l10n, Duration elapsed) {
    if (elapsed.isNegative || elapsed.inMinutes < 1) {
      return l10n.requestDetailAgoJustNow;
    }
    if (elapsed.inHours < 1) {
      return l10n.requestDetailAgoMinutes(elapsed.inMinutes);
    }
    if (elapsed.inDays < 1) {
      return l10n.requestDetailAgoHours(elapsed.inHours);
    }
    return l10n.requestDetailAgoDays(elapsed.inDays);
  }
}

class _MatchStatusChip extends StatelessWidget {
  const _MatchStatusChip({required this.status});

  final MatchStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final success = successPalette(theme);

    final (
      IconData icon,
      String label,
      Color bg,
      Color fg,
    ) = status == MatchStatus.donated
        ? (
            Icons.volunteer_activism_rounded,
            l10n.requestDetailDonorStatusDonated,
            success.container,
            success.onContainer,
          )
        : (
            Icons.check_circle_outline_rounded,
            l10n.requestDetailDonorStatusAccepted,
            colors.primaryContainer,
            colors.onPrimaryContainer,
          );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.r, color: fg),
          SizedBox(width: 4.w),
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: fg)),
        ],
      ),
    );
  }
}
