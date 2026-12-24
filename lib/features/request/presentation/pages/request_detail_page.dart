import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/confirm_donation_cubit.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/contact_cubit.dart';
import 'package:blood_donor_finder/features/incoming/presentation/widgets/contact_widgets.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/build_share_text.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/map_tile_provider.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/request_detail_cubit.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_donors_section.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_hospital_map_card.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_status_chip.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_timeline_card.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

/// Owner-only request detail, hospital map, timeline, live card and actions.
class RequestDetailPage extends StatefulWidget {
  const RequestDetailPage({required this.requestId, super.key});

  final String requestId;

  @override
  State<RequestDetailPage> createState() => _RequestDetailPageState();
}

class _RequestDetailPageState extends State<RequestDetailPage> {
  late final RequestDetailCubit _cubit;
  late final ConfirmDonationCubit _confirmCubit;
  late final BuildShareText _buildShareText;
  late final MapTileProvider _tileProvider;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<RequestDetailCubit>();
    _confirmCubit = getIt<ConfirmDonationCubit>();
    _buildShareText = getIt<BuildShareText>();
    _tileProvider = getIt<MapTileProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_cubit.load(widget.requestId));
      }
    });
  }

  @override
  void dispose() {
    unawaited(_confirmCubit.close());
    unawaited(_cubit.close());
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.requestsPath);
    }
  }

  Future<void> _openLiveSearch(String requestId) async {
    await context.push<void>(AppRoutes.requestSearchingLocation(requestId));
    if (mounted) {
      unawaited(_cubit.refresh());
    }
  }

  void _createSimilar(RequestDetail detail) {
    unawaited(
      context.push<void>(
        AppRoutes.newRequestPath,
        extra: detail.toSimilarDraft(),
      ),
    );
  }

  Future<void> _openDirections() async {
    final opened = await _cubit.openDirections();
    if (!opened && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.requestDetailDirectionsFailed)),
        );
    }
  }

  Future<void> _openDonorContact(String matchId) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.cardRadius.r),
        ),
      ),
      builder: (context) => BlocProvider<ContactCubit>(
        create: (_) => getIt<ContactCubit>()..load(matchId),
        child: RequesterContactSheet(
          matchId: matchId,
          onBlocked: () async {
            if (mounted) {
              await _cubit.refresh();
            }
          },
        ),
      ),
    );
  }

  Future<void> _handleDonorBlocked(String _) async {
    await _cubit.refresh();
  }

  Future<void> _share(RequestDetail detail) async {
    final l10n = context.l10n;
    final text = _buildShareText.forDetails(
      patientBloodGroup: detail.patientBloodGroup,
      units: detail.units,
      hospitalName: detail.hospitalName,
      neededByText: formatLocalDateTime(context, detail.neededBy),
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

  Future<void> _confirmComplete() async {
    if (!_cubit.state.canClose) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.requestDetailCompleteTitle),
          content: Text(l10n.requestDetailCompleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.searchingKeepRequest),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: AppColors.onSuccess,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.requestDetailConfirmComplete),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      unawaited(_cubit.markCompleted());
    }
  }

  Future<void> _confirmCancel() async {
    if (!_cubit.state.canClose) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.searchingCancelTitle),
          content: Text(l10n.requestDetailCancelBody),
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

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _markDonated(MatchSummary match) async {
    if (_cubit.state.detail?.isOpen != true || _confirmCubit.state.isBusy) {
      return;
    }
    final gapLoaded = await _confirmCubit.loadGapDays();
    if (!mounted) {
      return;
    }
    if (!gapLoaded) {
      final code = _confirmCubit.state.failureCode;
      _showMessage(
        code == null
            ? context.l10n.markDonationGapLoadFailed
            : ErrorCodeMapper.map(code, context.l10n),
      );
      _confirmCubit.clearOutcome();
      return;
    }
    final l10n = context.l10n;
    final days = _confirmCubit.state.gapDays ?? 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.markDonationDialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: colors.error,
                    size: 24.r,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(l10n.markDonationDialogBody(days)),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.markDonationCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.markDonationConfirm),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      unawaited(_confirmCubit.markDonated(match.id));
    }
  }

  void _onConfirmChanged(ConfirmDonationState state) {
    if (state.status == ConfirmDonationStatus.success) {
      _showMessage(context.l10n.markDonationSuccess);
      _confirmCubit.clearOutcome();
      unawaited(_cubit.refresh());
      return;
    }
    if (state.status != ConfirmDonationStatus.failure ||
        state.failureCode == null) {
      return;
    }
    final code = state.failureCode!;
    _showMessage(ErrorCodeMapper.map(code, context.l10n));
    if (_isStaleDonationCode(code)) {
      unawaited(_cubit.refresh());
    }
    _confirmCubit.clearOutcome();
  }

  bool _isStaleDonationCode(String code) {
    return code == BackendErrorCode.notAllowed ||
        code == BackendErrorCode.requestClosed ||
        code == BackendErrorCode.requestNotFound ||
        code == BackendErrorCode.matchNotFound ||
        code == BackendErrorCode.alreadyResponded ||
        code == BackendErrorCode.invalidStatus;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RequestDetailCubit>.value(value: _cubit),
        BlocProvider<ConfirmDonationCubit>.value(value: _confirmCubit),
      ],
      child: BlocListener<ConfirmDonationCubit, ConfirmDonationState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            (current.status == ConfirmDonationStatus.success ||
                current.status == ConfirmDonationStatus.failure),
        listener: (context, state) => _onConfirmChanged(state),
        child: BlocConsumer<RequestDetailCubit, RequestDetailState>(
          listenWhen: (previous, current) =>
              previous.closeFailureCode != current.closeFailureCode &&
              current.closeFailureCode != null,
          listener: (context, state) {
            final code = state.closeFailureCode;
            if (code == null) {
              return;
            }
            _showMessage(ErrorCodeMapper.map(code, context.l10n));
            _cubit.clearCloseFailure();
          },
          builder: (context, state) {
            final l10n = context.l10n;
            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  onPressed: _goBack,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                title: Text(l10n.requestDetailTitle),
              ),
              body: SafeArea(
                top: false,
                child: BlocBuilder<ConfirmDonationCubit, ConfirmDonationState>(
                  builder: (context, confirmState) =>
                      _buildBody(context, state, confirmState),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    RequestDetailState state,
    ConfirmDonationState confirmState,
  ) {
    final l10n = context.l10n;
    final detail = state.detail;
    if (state.status == RequestDetailStatus.ready && detail != null) {
      final isMarking =
          confirmState.status == ConfirmDonationStatus.loadingGap ||
          confirmState.status == ConfirmDonationStatus.submitting;
      return _DetailContent(
        state: state,
        detail: detail,
        tileProvider: _tileProvider,
        isMarkingDonation: isMarking,
        markingMatchId: confirmState.matchId,
        onRefresh: _cubit.refresh,
        onGetDirections: () => unawaited(_openDirections()),
        onOpenLiveSearch: () => unawaited(_openLiveSearch(detail.id)),
        onComplete: () => unawaited(_confirmComplete()),
        onCancel: () => unawaited(_confirmCancel()),
        onShare: () => unawaited(_share(detail)),
        onCreateSimilar: () => _createSimilar(detail),
        onContact: (matchId) => unawaited(_openDonorContact(matchId)),
        onMarkDonated: (match) => unawaited(_markDonated(match)),
        onDonorBlocked: _handleDonorBlocked,
      );
    }

    return switch (state.status) {
      RequestDetailStatus.notFound => _StatusMessageView(
        icon: Icons.search_off_rounded,
        title: l10n.searchingNotFoundTitle,
        body: l10n.searchingNotFoundBody,
        primaryLabel: l10n.requestDetailBackButton,
        onPrimary: _goBack,
      ),
      RequestDetailStatus.offline => _StatusMessageView(
        icon: Icons.cloud_off_rounded,
        title: l10n.offlineTitle,
        body: l10n.offlineBody,
        primaryLabel: l10n.retry,
        onPrimary: () => unawaited(_cubit.retry()),
        secondaryLabel: l10n.requestDetailBackButton,
        onSecondary: _goBack,
      ),
      RequestDetailStatus.failure => _StatusMessageView(
        icon: Icons.error_outline_rounded,
        title: l10n.searchingLoadFailedTitle,
        body: ErrorCodeMapper.map(state.failureCode, l10n),
        primaryLabel: l10n.retry,
        onPrimary: () => unawaited(_cubit.retry()),
        secondaryLabel: l10n.requestDetailBackButton,
        onSecondary: _goBack,
      ),
      _ => _DetailSkeleton(l10n: l10n),
    };
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.state,
    required this.detail,
    required this.tileProvider,
    required this.isMarkingDonation,
    required this.markingMatchId,
    required this.onRefresh,
    required this.onGetDirections,
    required this.onOpenLiveSearch,
    required this.onComplete,
    required this.onCancel,
    required this.onShare,
    required this.onCreateSimilar,
    required this.onContact,
    required this.onMarkDonated,
    required this.onDonorBlocked,
  });

  final RequestDetailState state;
  final RequestDetail detail;
  final MapTileProvider tileProvider;
  final bool isMarkingDonation;
  final String? markingMatchId;
  final Future<void> Function() onRefresh;
  final VoidCallback onGetDirections;
  final VoidCallback onOpenLiveSearch;
  final VoidCallback onComplete;
  final VoidCallback onCancel;
  final VoidCallback onShare;
  final VoidCallback onCreateSimilar;
  final ValueChanged<String> onContact;
  final ValueChanged<MatchSummary> onMarkDonated;
  final Future<void> Function(String) onDonorBlocked;

  @override
  Widget build(BuildContext context) {
    final now = state.now ?? DateTime.now();
    final showBanner = state.isOffline || state.refreshFailureCode != null;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
        children: [
          if (showBanner) ...[
            _OfflineRefreshBanner(
              isOffline: state.isOffline,
              onRetry: () => unawaited(onRefresh()),
            ),
            SizedBox(height: 12.h),
          ],
          _HeaderCard(detail: detail),
          SizedBox(height: 12.h),
          RequestHospitalMapCard(
            latitude: detail.latitude,
            longitude: detail.longitude,
            hospitalName: detail.hospitalName,
            tileProvider: tileProvider,
            onGetDirections: onGetDirections,
          ),
          SizedBox(height: 12.h),
          RequestTimelineCard(
            steps: state.timeline,
            acceptedCount: detail.acceptedCount,
          ),
          if (detail.isOpen) ...[
            SizedBox(height: 12.h),
            _LiveSearchCard(
              detail: detail,
              progress: state.searchProgress,
              onOpenLiveSearch: onOpenLiveSearch,
            ),
          ],
          SizedBox(height: 16.h),
          RequestDonorsSection(
            donors: detail.matches,
            now: now,
            onContact: onContact,
            requestIsOpen: detail.isOpen,
            isMarkingDonation: isMarkingDonation,
            markingMatchId: markingMatchId,
            onMarkDonated: onMarkDonated,
            onDonorBlocked: onDonorBlocked,
          ),
          SizedBox(height: 20.h),
          _ActionsSection(
            detail: detail,
            isClosing: state.isClosing,
            canClose: state.canClose,
            onComplete: onComplete,
            onCancel: onCancel,
            onShare: onShare,
            onCreateSimilar: onCreateSimilar,
          ),
        ],
      ),
    );
  }
}

class _OfflineRefreshBanner extends StatelessWidget {
  const _OfflineRefreshBanner({required this.isOffline, required this.onRetry});

  final bool isOffline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final palette = accentPalette(theme);
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 4.w, 8.h),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.cloud_off_rounded : Icons.sync_problem_rounded,
            size: 20.r,
            color: palette.onContainer,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              isOffline
                  ? l10n.requestDetailOfflineBanner
                  : l10n.requestDetailRefreshFailed,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.onContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: palette.onContainer),
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.detail});

  final RequestDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final note = detail.note?.trim();

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BloodGroupBadge(bloodGroup: detail.patientBloodGroup),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.hospitalName,
                        style: theme.textTheme.titleMedium,
                      ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 6.h,
                        children: [
                          RequestStatusChip(status: detail.status),
                          RequestUrgencyChip(urgency: detail.urgency),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.requestUnitsValue(detail.units),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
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
                      formatLocalDateTime(context, detail.neededBy),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (note != null && note.isNotEmpty) ...[
              SizedBox(height: 10.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.notes_rounded,
                    size: 18.r,
                    color: colors.onSurfaceVariant,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.requestDetailNoteLabel,
                          style: theme.textTheme.labelMedium,
                        ),
                        SizedBox(height: 2.h),
                        Text(note, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LiveSearchCard extends StatelessWidget {
  const _LiveSearchCard({
    required this.detail,
    required this.progress,
    required this.onOpenLiveSearch,
  });

  final RequestDetail detail;
  final SearchProgress? progress;
  final VoidCallback onOpenLiveSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    final notified = progress?.notifiedCount ?? detail.notifiedCount;
    final accepted = progress?.acceptedForUnits ?? detail.acceptedForUnits;
    final declined =
        progress?.declinedCount ??
        detail.matches.where((m) => m.status == MatchStatus.declined).length;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.bolt_rounded, size: 20.r, color: colors.primary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    l10n.requestDetailLiveTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _LiveStatTile(
                    value: '$notified',
                    label: l10n.searchingStatNotified,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _LiveStatTile(
                    value: '$accepted/${detail.units}',
                    label: l10n.searchingStatAccepted,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _LiveStatTile(
                    value: '$declined',
                    label: l10n.searchingStatDeclined,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: onOpenLiveSearch,
                icon: const Icon(Icons.radar_rounded),
                label: Text(l10n.requestDetailOpenLiveSearch),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveStatTile extends StatelessWidget {
  const _LiveStatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      label: '$label: $value',
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionsSection extends StatelessWidget {
  const _ActionsSection({
    required this.detail,
    required this.isClosing,
    required this.canClose,
    required this.onComplete,
    required this.onCancel,
    required this.onShare,
    required this.onCreateSimilar,
  });

  final RequestDetail detail;
  final bool isClosing;
  final bool canClose;
  final VoidCallback onComplete;
  final VoidCallback onCancel;
  final VoidCallback onShare;
  final VoidCallback onCreateSimilar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    if (!detail.isOpen) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onCreateSimilar,
          icon: const Icon(Icons.add_circle_outline_rounded),
          label: Text(l10n.searchingCreateSimilar),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: AppColors.onSuccess,
            ),
            onPressed: canClose ? onComplete : null,
            icon: isClosing
                ? SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.onSuccess,
                    ),
                  )
                : const Icon(Icons.check_circle_outline_rounded),
            label: Text(
              isClosing
                  ? l10n.requestDetailCompleting
                  : l10n.requestDetailMarkCompleted,
            ),
          ),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onShare,
            icon: const Icon(Icons.share_outlined),
            label: Text(l10n.searchingShare),
          ),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              side: BorderSide(color: colors.error.withValues(alpha: 0.5)),
            ),
            onPressed: canClose ? onCancel : null,
            icon: const Icon(Icons.close_rounded),
            label: Text(l10n.searchingCancelRequest),
          ),
        ),
      ],
    );
  }
}

class _StatusMessageView extends StatelessWidget {
  const _StatusMessageView({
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

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: l10n.loading,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkeletonBox(height: 48, width: 48, borderRadius: 14),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonBox(height: 18, width: 180),
                            SizedBox(height: 8),
                            SkeletonBox(height: 14, width: 120),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  SkeletonBox(height: 14, width: 220),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 18, width: 150),
                  SizedBox(height: 12),
                  SkeletonBox(
                    height: 140,
                    width: double.infinity,
                    borderRadius: 12,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 18, width: 140),
                  SizedBox(height: 14),
                  SkeletonBox(height: 14, width: 200),
                  SizedBox(height: 12),
                  SkeletonBox(height: 14, width: 220),
                  SizedBox(height: 12),
                  SkeletonBox(height: 14, width: 180),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
