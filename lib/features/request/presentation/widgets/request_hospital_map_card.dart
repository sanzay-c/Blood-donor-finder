import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/map_tile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

/// Non-interactive hospital map preview with a "Get directions" action.
class RequestHospitalMapCard extends StatelessWidget {
  const RequestHospitalMapCard({
    required this.latitude,
    required this.longitude,
    required this.hospitalName,
    required this.tileProvider,
    required this.onGetDirections,
    super.key,
  });

  final double latitude;
  final double longitude;
  final String hospitalName;
  final MapTileProvider tileProvider;
  final VoidCallback onGetDirections;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final center = LatLng(latitude, longitude);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.map_outlined, size: 20.r, color: colors.primary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    l10n.requestDetailMapTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.controlRadius),
              child: SizedBox(
                height: RequestConstants.detailMapHeight.h,
                child: AbsorbPointer(
                  child: Stack(
                    children: [
                      FlutterMap(
                        options: MapOptions(
                          initialCenter: center,
                          initialZoom: RequestConstants.detailMapZoom,
                          minZoom: tileProvider.minZoom,
                          maxZoom: tileProvider.maxZoom,
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.none,
                          ),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: tileProvider.tileUrlTemplate,
                            userAgentPackageName:
                                tileProvider.userAgentPackageName,
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: center,
                                width: 40.r,
                                height: 40.r,
                                alignment: Alignment.topCenter,
                                child: Icon(
                                  Icons.location_on_rounded,
                                  size: 36.r,
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: ColoredBox(
                          color: colors.surface.withValues(alpha: 0.85),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              '© ${tileProvider.attribution}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onGetDirections,
                icon: const Icon(Icons.directions_rounded),
                label: Text(l10n.requestDetailGetDirections),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
