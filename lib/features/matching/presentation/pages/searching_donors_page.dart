import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:blood_donor_finder/features/matching/domain/constants/matching_constants.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/build_share_text.dart';
import 'package:blood_donor_finder/features/matching/presentation/bloc/search_progress_cubit.dart';
import 'package:blood_donor_finder/features/matching/presentation/widgets/search_radar.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

class SearchingDonorsPage extends StatefulWidget {
  const SearchingDonorsPage({required this.requestId, super.key});

  final String requestId;

  @override
  State<SearchingDonorsPage> createState() => _SearchingDonorsPageState();
}

class _SearchingDonorsPageState extends State<SearchingDonorsPage> {
  late final SearchProgressCubit _cubit;
  late final BuildShareText _buildShareText;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<SearchProgressCubit>();
    _buildShareText = getIt<BuildShareText>();
    _cubit.start(widget.requestId);
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.homePath);
    }
  }

  void _goHome() {
    context.go(AppRoutes.homePath);
  }

  Future<void> _share(SearchProgress progress) async {
    final l10n = context.l10n;
    final text = _buildShareText(
      progress: progress,
      neededByText: formatLocalDateTime(context, progress.neededBy),
      labels: ShareTextLabels(
        appName: l10n.appName,
        bloodGroupLabel: l10n.requestBloodGroupLabel,
        unitsLabel: l10n.requestUnitsLabel,
        hospitalLabel: l10n.requestHospitalLabel,
        neededByLabel: l10n.requestNeededByLabel,
      ),
    );
    try {
      final renderObject = context.findRenderObject();
      final origin = renderObject is RenderBox && renderObject.hasSize
          ? renderObject.localToGlobal(Offset.zero) & renderObject.size
          : null;
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: l10n.searchingShareSubject,
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.searchingShareFailed)));
    }
  }

  Future<void> _confirmCancel() async {
    if (_cubit.state.isCancelling) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.searchingCancelTitle),
          content: Text(l10n.searchingCancelBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.searchingKeepRequest),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.searchingCancelRequest),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      unawaited(_cubit.cancelRequest());
    }
  }

  void _openDonors(SearchProgress progress) {
    context.push<void>(AppRoutes.requestDetailsLocation(progress.requestId));
  }

  void _createSimilar(SearchProgress progress) {
    context.push<void>(
      AppRoutes.newRequestPath,
      extra: progress.toSimilarDraft(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SearchProgressCubit, SearchProgressState>(
      listenWhen: (previous, current) =>
          previous.cancelFailureCode != current.cancelFailureCode &&
          current.cancelFailureCode != null,
      listener: (context, state) {
        final code = state.cancelFailureCode;
        if (code == null) {
          return;
        }
        final l10n = context.l10n;
        final messenger = ScaffoldMessenger.of(context);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(ErrorCodeMapper.map(code, l10n))),
          );
        _cubit.clearCancelFailure();
      },
      builder: (context, state) {
        final progress = state.progress;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _SearchingHeader(
                  title: _titleFor(context, progress),
                  hospitalName: progress?.hospitalName,
                  onBack: _goBack,
                ),
                Expanded(child: _buildBody(context, state)),
              ],
            ),
          ),
        );
      },
    );
  }

  String _titleFor(BuildContext context, SearchProgress? progress) {
    final l10n = context.l10n;
    final status = progress?.status;
    return switch (status) {
      RequestStatus.fulfilled => l10n.searchingHeroFulfilled,
      RequestStatus.cancelled => l10n.searchingHeroCancelled,
      RequestStatus.expired => l10n.searchingHeroExpired,
      _ => l10n.searchingTitle,
    };
  }

  Widget _buildBody(BuildContext context, SearchProgressState state) {
    final progress = state.progress;
    if (state.status == SearchProgressStatus.ready && progress != null) {
      return _ProgressContent(
        state: state,
        progress: progress,
        onRetry: () => unawaited(_cubit.retry()),
        onShare: () => unawaited(_share(progress)),
        onCancel: () => unawaited(_confirmCancel()),
        onViewDonors: () => _openDonors(progress),
        onCreateSimilar: () => _createSimilar(progress),
        onBackHome: _goHome,
      );
    }

    final l10n = context.l10n;
    return switch (state.status) {
      SearchProgressStatus.notFound => _MessageState(
        icon: Icons.search_off_rounded,
        title: l10n.searchingNotFoundTitle,
        body: l10n.searchingNotFoundBody,
        primaryLabel: l10n.requestBackHome,
        onPrimary: _goHome,
      ),
      SearchProgressStatus.failure => _MessageState(
        icon: state.isOffline
            ? Icons.cloud_off_rounded
            : Icons.error_outline_rounded,
        title: state.isOffline
            ? l10n.offlineTitle
            : l10n.searchingLoadFailedTitle,
        body: state.isOffline
            ? l10n.offlineBody
            : ErrorCodeMapper.map(state.failureCode, l10n),
        primaryLabel: l10n.retry,
        onPrimary: () => unawaited(_cubit.retry()),
        secondaryLabel: l10n.requestBackHome,
        onSecondary: _goHome,
      ),
      _ => _LoadingState(l10n: l10n),
    };
  }
}

class _SearchingHeader extends StatelessWidget {
  const _SearchingHeader({
    required this.title,
    required this.hospitalName,
    required this.onBack,
  });

  final String title;
  final String? hospitalName;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hospital = hospitalName?.trim();

    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 4.h, 16.w, 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall,
                  ),
                  if (hospital != null && hospital.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(
                      hospital,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SearchRadar(),
            SizedBox(height: 16.h),
            Text(
              l10n.searchingLoading,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88.r,
              height: 88.r,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 42.r, color: colors.onSurfaceVariant),
            ),
            SizedBox(height: 20.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            SizedBox(height: 8.h),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onPrimary,
                child: Text(primaryLabel),
              ),
            ),
            if (secondaryLabel != null && onSecondary != null) ...[
              SizedBox(height: 8.h),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onSecondary,
                  child: Text(secondaryLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressContent extends StatelessWidget {
  const _ProgressContent({
    required this.state,
    required this.progress,
    required this.onRetry,
    required this.onShare,
    required this.onCancel,
    required this.onViewDonors,
    required this.onCreateSimilar,
    required this.onBackHome,
  });

  final SearchProgressState state;
  final SearchProgress progress;
  final VoidCallback onRetry;
  final VoidCallback onShare;
  final VoidCallback onCancel;
  final VoidCallback onViewDonors;
  final VoidCallback onCreateSimilar;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final now = state.now ?? DateTime.now();
    final isOpen = progress.isOpen;
    final accepted = progress.acceptedForUnits;
    final showAccepted = isOpen && accepted > 0;
    final showNoDonors = isOpen && progress.noDonorsNotified;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
            children: [
              if (state.isOffline && state.lastUpdatedAt != null)
                _ConnectionBanner(
                  icon: Icons.cloud_off_rounded,
                  message: context.l10n.searchingOfflineBanner(
                    formatLocalTime(context, state.lastUpdatedAt!),
                  ),
                  onRetry: onRetry,
                )
              else if (state.refreshFailureCode != null)
                _ConnectionBanner(
                  icon: Icons.sync_problem_rounded,
                  message: context.l10n.searchingRefreshFailed,
                  onRetry: onRetry,
                ),
              if (state.isOffline || state.refreshFailureCode != null)
                SizedBox(height: 12.h),
              if (progress.isTerminal)
                _TerminalCard(progress: progress)
              else
                _HeroCard(progress: progress),
              SizedBox(height: 12.h),
              _RequestSummaryCard(progress: progress),
              SizedBox(height: 12.h),
              _StatsCard(progress: progress),
              if (showAccepted) ...[
                SizedBox(height: 12.h),
                _AcceptedCard(progress: progress, onViewDonors: onViewDonors),
              ],
              if (showNoDonors) ...[
                SizedBox(height: 12.h),
                const _NoDonorsCard(),
              ],
              if (isOpen) ...[
                SizedBox(height: 12.h),
                _SearchAreaCard(progress: progress, now: now),
              ],
            ],
          ),
        ),
        _ActionBar(
          progress: progress,
          isCancelling: state.isCancelling,
          onShare: onShare,
          onCancel: onCancel,
          onViewDonors: onViewDonors,
          onCreateSimilar: onCreateSimilar,
          onBackHome: onBackHome,
        ),
      ],
    );
  }
}

class _ConnectionBanner extends StatelessWidget {
  const _ConnectionBanner({
    required this.icon,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = accentPalette(theme);
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 4.w, 8.h),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.r, color: palette.onContainer),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.onContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: colors.onSurface),
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.progress});

  final SearchProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final enough = progress.hasEnoughAccepted;
    final accepted = progress.acceptedForUnits;
    final title = enough
        ? l10n.searchingHeroEnoughAccepted
        : accepted > 0
        ? l10n.searchingHeroResponding
        : l10n.searchingHeroSearching;
    final subtitle = enough
        ? l10n.searchingHeroSubtitleEnough
        : l10n.searchingHeroSubtitle(
            progress.patientBloodGroup.value,
            progress.radiusKm,
            progress.hospitalName,
          );

    return Card(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
        child: Column(
          children: [
            const SearchRadar(),
            SizedBox(height: 8.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TerminalCard extends StatelessWidget {
  const _TerminalCard({required this.progress});

  final SearchProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final success = successPalette(theme);
    final accent = accentPalette(theme);

    final (
      IconData icon,
      String title,
      String body,
      Color container,
      Color onContainer,
    ) = switch (progress.status) {
      RequestStatus.fulfilled => (
        Icons.check_circle_rounded,
        l10n.searchingHeroFulfilled,
        l10n.searchingFulfilledBody,
        success.container,
        success.onContainer,
      ),
      RequestStatus.expired => (
        Icons.hourglass_bottom_rounded,
        l10n.searchingHeroExpired,
        l10n.searchingExpiredBody,
        accent.container,
        accent.onContainer,
      ),
      _ => (
        Icons.cancel_rounded,
        l10n.searchingHeroCancelled,
        l10n.searchingCancelledBody,
        colors.surfaceContainerHigh,
        colors.onSurfaceVariant,
      ),
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: onContainer.withValues(alpha: 0.16)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 56.r, color: onContainer),
          SizedBox(height: 12.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(color: onContainer),
          ),
          SizedBox(height: 8.h),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: onContainer),
          ),
        ],
      ),
    );
  }
}

class _RequestSummaryCard extends StatelessWidget {
  const _RequestSummaryCard({required this.progress});

  final SearchProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48.r,
                  height: 48.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    progress.patientBloodGroup.value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progress.hospitalName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      SizedBox(height: 6.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 6.h,
                        children: [
                          _InfoChip(
                            label: l10n.requestUnitsValue(progress.units),
                          ),
                          _UrgencyChip(urgency: progress.urgency),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Divider(height: 1, color: colors.outlineVariant),
            SizedBox(height: 12.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 18.r,
                  color: colors.onSurfaceVariant,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    l10n.neededByDateTime(
                      formatLocalDateTime(context, progress.neededBy),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UrgencyChip extends StatelessWidget {
  const _UrgencyChip({required this.urgency});

  final RequestUrgency urgency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final (
      String label,
      Color background,
      Color foreground,
    ) = switch (urgency) {
      RequestUrgency.normal => (
        l10n.urgencyNormal,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      RequestUrgency.urgent => (
        l10n.urgencyUrgent,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      RequestUrgency.critical => (
        l10n.urgencyCritical,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(color: foreground),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.progress});

  final SearchProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bolt_rounded, size: 20.r, color: colors.primary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    l10n.searchingLiveCounts,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    value: '${progress.notifiedCount}',
                    label: l10n.searchingStatNotified,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _StatTile(
                    value: '${progress.acceptedForUnits}/${progress.units}',
                    label: l10n.searchingStatAccepted,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _StatTile(
                    value: '${progress.declinedCount}',
                    label: l10n.searchingStatDeclined,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      label: '$label: $value',
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.primary,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AcceptedCard extends StatelessWidget {
  const _AcceptedCard({required this.progress, required this.onViewDonors});

  final SearchProgress progress;
  final VoidCallback onViewDonors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final palette = successPalette(theme);
    final enough = progress.hasEnoughAccepted;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.people_alt_rounded,
                size: 22.r,
                color: palette.onContainer,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      enough
                          ? l10n.searchingAcceptedTitleEnough
                          : l10n.searchingAcceptedTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: palette.onContainer,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      l10n.searchingAcceptedProgress(
                        progress.acceptedForUnits,
                        progress.units,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.onContainer,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      l10n.searchingAcceptedBody,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.onContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          FilledButton.icon(
            onPressed: onViewDonors,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(l10n.searchingViewDonors),
            style: FilledButton.styleFrom(
              backgroundColor: palette.onContainer,
              foregroundColor: palette.container,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoDonorsCard extends StatelessWidget {
  const _NoDonorsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 22.r,
                  color: colors.primary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    l10n.searchingNoDonorsTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.searchingNoDonorsBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 12.h),
            _TipRow(icon: Icons.share_outlined, text: l10n.searchingTipShare),
            SizedBox(height: 8.h),
            _TipRow(
              icon: Icons.phone_iphone_rounded,
              text: l10n.searchingTipReachable,
            ),
            SizedBox(height: 8.h),
            _TipRow(
              icon: Icons.travel_explore_rounded,
              text: l10n.searchingTipExpand,
            ),
          ],
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18.r, color: colors.primary),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchAreaCard extends StatelessWidget {
  const _SearchAreaCard({required this.progress, required this.now});

  final SearchProgress progress;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final nextBatchRemaining = progress.nextBatchAt.difference(now);
    final nextBatchText = progress.isNextBatchSoon(now)
        ? l10n.searchingNextBatchSoon
        : l10n.searchingNextBatchIn(_ceilMinutes(nextBatchRemaining));
    final expiryRemaining = progress.remainingUntilExpiry(now);
    final expiryText = expiryRemaining.inSeconds <= 0
        ? l10n.searchingExpiresSoon
        : l10n.searchingExpiresIn(_formatDuration(context, expiryRemaining));

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.travel_explore_rounded,
                  size: 20.r,
                  color: colors.primary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    l10n.searchingAreaTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.searchingRadiusValue(progress.radiusKm),
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: 2.h),
            Text(
              l10n.searchingRadiusHint(MatchingConstants.maxRadiusKm),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 12.h),
            Divider(height: 1, color: colors.outlineVariant),
            SizedBox(height: 12.h),
            _AreaRow(icon: Icons.schedule_rounded, text: nextBatchText),
            SizedBox(height: 8.h),
            _AreaRow(icon: Icons.timer_outlined, text: expiryText),
          ],
        ),
      ),
    );
  }

  int _ceilMinutes(Duration duration) {
    if (duration.inSeconds <= 0) {
      return 0;
    }
    return (duration.inSeconds / 60).ceil();
  }

  String _formatDuration(BuildContext context, Duration duration) {
    final totalMinutes = _ceilMinutes(duration);
    if (totalMinutes <= 0) {
      return context.l10n.searchingExpiresSoon;
    }
    if (totalMinutes >= 60) {
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;
      return context.l10n.searchingDurationHoursMinutes(hours, minutes);
    }
    return context.l10n.searchingDurationMinutes(totalMinutes);
  }
}

class _AreaRow extends StatelessWidget {
  const _AreaRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18.r, color: colors.onSurfaceVariant),
        SizedBox(width: 8.w),
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.progress,
    required this.isCancelling,
    required this.onShare,
    required this.onCancel,
    required this.onViewDonors,
    required this.onCreateSimilar,
    required this.onBackHome,
  });

  final SearchProgress progress;
  final bool isCancelling;
  final VoidCallback onShare;
  final VoidCallback onCancel;
  final VoidCallback onViewDonors;
  final VoidCallback onCreateSimilar;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
        child: progress.isTerminal
            ? _buildTerminalActions(context)
            : _buildOpenActions(context),
      ),
    );
  }

  Widget _buildOpenActions(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          onPressed: isCancelling ? null : onShare,
          icon: const Icon(Icons.share_rounded),
          label: Text(l10n.searchingShare),
        ),
        SizedBox(height: 8.h),
        OutlinedButton.icon(
          onPressed: isCancelling ? null : onCancel,
          icon: isCancelling
              ? SizedBox(
                  width: 18.r,
                  height: 18.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.error,
                  ),
                )
              : const Icon(Icons.close_rounded),
          label: Text(
            isCancelling
                ? l10n.searchingCancelling
                : l10n.searchingCancelRequest,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.error,
            side: BorderSide(color: colors.error.withValues(alpha: 0.5)),
          ),
        ),
      ],
    );
  }

  Widget _buildTerminalActions(BuildContext context) {
    final l10n = context.l10n;
    final fulfilled = progress.status == RequestStatus.fulfilled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton.icon(
          onPressed: fulfilled ? onViewDonors : onCreateSimilar,
          icon: Icon(
            fulfilled
                ? Icons.people_alt_rounded
                : Icons.add_circle_outline_rounded,
          ),
          label: Text(
            fulfilled ? l10n.searchingViewDonors : l10n.searchingCreateSimilar,
          ),
        ),
        SizedBox(height: 8.h),
        OutlinedButton(
          onPressed: onBackHome,
          child: Text(l10n.requestBackHome),
        ),
      ],
    );
  }
}
