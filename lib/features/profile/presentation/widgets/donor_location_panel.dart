import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shows why/where/when the app needs approximate location during registration.
class DonorLocationPanel extends StatelessWidget {
  const DonorLocationPanel({
    required this.isLocating,
    required this.location,
    required this.failure,
    required this.onLocate,
    required this.onOpenSettings,
    super.key,
  });

  final bool isLocating;
  final GeoPoint? location;
  final Failure? failure;
  final VoidCallback onLocate;
  final ValueChanged<LocationSettingsTarget> onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    if (isLocating) {
      return _PanelCard(
        child: Column(
          children: [
            SizedBox(
              width: 32.r,
              height: 32.r,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                semanticsLabel: l10n.donorLocationFinding,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.donorLocationFinding,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    if (failure != null) {
      return _FailurePanel(
        reason: failure is LocationFailure
            ? (failure! as LocationFailure).reason
            : LocationFailureReason.unavailable,
        onLocate: onLocate,
        onOpenSettings: onOpenSettings,
      );
    }

    if (location != null) {
      return _PanelCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _IconBadge(
                  icon: Icons.check_rounded,
                  background: _successContainer(context),
                  foreground: _onSuccessContainer(context),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.donorLocationFoundTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        l10n.donorLocationFoundBody,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onLocate,
                icon: Icon(Icons.my_location_rounded, size: 18.r),
                label: Text(l10n.donorLocationUpdate),
              ),
            ),
          ],
        ),
      );
    }

    return _PanelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IconBadge(
                icon: Icons.location_on_rounded,
                background: theme.colorScheme.primaryContainer,
                foreground: theme.colorScheme.onPrimaryContainer,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.donorStepLocationTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      l10n.donorStepLocationBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _PrivacyPoint(text: l10n.donorLocationPrivacyPoint1),
          SizedBox(height: 8.h),
          _PrivacyPoint(text: l10n.donorLocationPrivacyPoint2),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onLocate,
              icon: Icon(Icons.my_location_rounded, size: 18.r),
              label: Text(l10n.donorLocationAllow),
            ),
          ),
        ],
      ),
    );
  }

  Color _successContainer(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSuccessContainer
        : AppColors.lightSuccessContainer;
  }

  Color _onSuccessContainer(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkOnSuccessContainer
        : AppColors.lightOnSuccessContainer;
  }
}

class _FailurePanel extends StatelessWidget {
  const _FailurePanel({
    required this.reason,
    required this.onLocate,
    required this.onOpenSettings,
  });

  final LocationFailureReason reason;
  final VoidCallback onLocate;
  final ValueChanged<LocationSettingsTarget> onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    final (title, body, icon) = switch (reason) {
      LocationFailureReason.servicesDisabled => (
        l10n.donorLocationServicesTitle,
        l10n.donorLocationServicesBody,
        Icons.location_off_rounded,
      ),
      LocationFailureReason.permissionDenied => (
        l10n.donorLocationDeniedTitle,
        l10n.donorLocationDeniedBody,
        Icons.location_disabled_rounded,
      ),
      LocationFailureReason.permissionDeniedForever => (
        l10n.donorLocationDeniedForeverTitle,
        l10n.donorLocationDeniedForeverBody,
        Icons.lock_outline_rounded,
      ),
      LocationFailureReason.unavailable => (
        l10n.donorLocationUnavailableTitle,
        l10n.donorLocationUnavailableBody,
        Icons.gps_off_rounded,
      ),
    };

    final primaryAction = switch (reason) {
      LocationFailureReason.servicesDisabled => (
        l10n.donorOpenLocationSettings,
        () => onOpenSettings(LocationSettingsTarget.location),
      ),
      LocationFailureReason.permissionDeniedForever => (
        l10n.donorOpenAppSettings,
        () => onOpenSettings(LocationSettingsTarget.app),
      ),
      LocationFailureReason.permissionDenied ||
      LocationFailureReason.unavailable => (l10n.donorTryAgain, onLocate),
    };

    final showSecondary =
        reason == LocationFailureReason.servicesDisabled ||
        reason == LocationFailureReason.permissionDeniedForever;

    return _PanelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IconBadge(
                icon: icon,
                background: theme.colorScheme.errorContainer,
                foreground: theme.colorScheme.onErrorContainer,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    SizedBox(height: 4.h),
                    Text(
                      body,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: primaryAction.$2,
              child: Text(primaryAction.$1),
            ),
          ),
          if (showSecondary) ...[
            SizedBox(height: 8.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onLocate,
                child: Text(l10n.donorTryAgain),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius.r),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: child,
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: 22.r, color: foreground),
    );
  }
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Icon(
            Icons.verified_user_outlined,
            size: 18.r,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
