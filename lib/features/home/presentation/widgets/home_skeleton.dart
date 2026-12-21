import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:flutter/material.dart';

/// Neutral placeholder block used by Home loading skeletons.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    required this.height,
    this.width,
    this.borderRadius = 8,
    super.key,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Visual tone for [HomeStatusCard].
enum HomeStatusTone { error, offline, neutral, success }

/// Reusable inline notice card with icon, supporting copy, and optional action.
class HomeStatusCard extends StatelessWidget {
  const HomeStatusCard({
    required this.icon,
    required this.body,
    this.title,
    this.actionLabel,
    this.onAction,
    this.tone = HomeStatusTone.neutral,
    this.centered = false,
    super.key,
  });

  final IconData icon;
  final String? title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final HomeStatusTone tone;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = switch (tone) {
      HomeStatusTone.error => (
        container: colors.errorContainer,
        onContainer: colors.onErrorContainer,
      ),
      HomeStatusTone.offline => accentPalette(theme),
      HomeStatusTone.success => successPalette(theme),
      HomeStatusTone.neutral => (
        container: colors.surfaceContainerHigh,
        onContainer: colors.onSurface,
      ),
    };
    final background = palette.container;
    final foreground = palette.onContainer;

    final textBlock = Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          Text(
            title!,
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: theme.textTheme.titleMedium?.copyWith(color: foreground),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          body,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: foreground),
              const SizedBox(width: 10),
              Expanded(child: textBlock),
            ],
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: colors.surface,
                foregroundColor: colors.onSurface,
                minimumSize: const Size(
                  AppTheme.minTouchTarget,
                  AppTheme.minTouchTarget,
                ),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
