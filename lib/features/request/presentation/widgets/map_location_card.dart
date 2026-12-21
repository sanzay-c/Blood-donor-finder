import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MapLocationCard extends StatelessWidget {
  const MapLocationCard({
    required this.hasLocation,
    required this.onTap,
    super.key,
  });

  final bool hasLocation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Material(
      color: hasLocation ? colors.primaryContainer : colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color: hasLocation ? colors.primary : colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 72.h),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            child: Row(
              children: [
                Icon(
                  hasLocation ? Icons.location_on_rounded : Icons.map_outlined,
                  size: 26.r,
                  color: hasLocation
                      ? colors.onPrimaryContainer
                      : colors.primary,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasLocation
                            ? l10n.requestMapSelected
                            : l10n.requestMapSelect,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: hasLocation
                              ? colors.onPrimaryContainer
                              : colors.onSurface,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        hasLocation
                            ? l10n.requestMapChange
                            : l10n.requestMapInstructions,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: hasLocation
                              ? colors.onPrimaryContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: hasLocation
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
