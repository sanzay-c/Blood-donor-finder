import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/map_tile_provider.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/location_picker_cubit.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_flow_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

class MapLocationPickerPage extends StatefulWidget {
  const MapLocationPickerPage({this.initial, super.key});

  final GeoPoint? initial;

  @override
  State<MapLocationPickerPage> createState() => _MapLocationPickerPageState();
}

class _MapLocationPickerPageState extends State<MapLocationPickerPage> {
  late final LocationPickerCubit _cubit;
  late final MapTileProvider _provider;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _cubit = getIt<LocationPickerCubit>()..setInitial(widget.initial);
    _provider = getIt<MapTileProvider>();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _cubit.close();
    super.dispose();
  }

  LatLng _latLng(GeoPoint point) {
    return LatLng(point.latitude, point.longitude);
  }

  GeoPoint _point(LatLng point) {
    return GeoPoint(latitude: point.latitude, longitude: point.longitude);
  }

  void _handleLocationState(LocationPickerState state) {
    final selected = state.selected;
    if (selected == null) {
      return;
    }
    _mapController.move(_latLng(selected), _mapController.camera.zoom);
  }

  Future<void> _openSettings(LocationSettingsTarget target) async {
    await _cubit.openSettings(target);
    if (mounted) {
      unawaited(_cubit.locate());
    }
  }

  void _confirm() {
    final selected = _cubit.state.selected;
    if (selected == null) {
      return;
    }
    Navigator.of(context).pop(selected);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final initial = widget.initial ?? _provider.fallbackCenter;

    return BlocProvider<LocationPickerCubit>.value(
      value: _cubit,
      child: BlocConsumer<LocationPickerCubit, LocationPickerState>(
        listenWhen: (previous, current) =>
            previous.selected != current.selected,
        listener: (context, state) => _handleLocationState(state),
        builder: (context, state) {
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  RequestFlowHeader(
                    title: l10n.requestMapTitle,
                    subtitle: l10n.requestMapInstructions,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: _latLng(initial),
                            initialZoom: _provider.initialZoom,
                            minZoom: _provider.minZoom,
                            maxZoom: _provider.maxZoom,
                            interactionOptions: const InteractionOptions(
                              flags:
                                  InteractiveFlag.all & ~InteractiveFlag.rotate,
                            ),
                            onTap: (_, point) {
                              _mapController.move(
                                point,
                                _mapController.camera.zoom,
                              );
                              _cubit.setSelected(_point(point));
                            },
                            onPositionChanged: (camera, hasGesture) {
                              if (hasGesture) {
                                _cubit.setSelected(_point(camera.center));
                              }
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: _provider.tileUrlTemplate,
                              userAgentPackageName:
                                  _provider.userAgentPackageName,
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: ColoredBox(
                                color: Theme.of(
                                  context,
                                ).colorScheme.surface.withValues(alpha: 0.85),
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: Text(
                                    '© ${_provider.attribution}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        IgnorePointer(
                          child: Center(
                            child: Transform.translate(
                              offset: const Offset(0, -22),
                              child: Icon(
                                Icons.location_on_rounded,
                                size: 44.r,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        if (state.isLocating)
                          const Positioned(
                            top: 12,
                            left: 16,
                            right: 16,
                            child: LinearProgressIndicator(),
                          ),
                      ],
                    ),
                  ),
                  if (state.hasIssue)
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                      child: _LocationIssueCard(
                        state: state,
                        onRetry: _cubit.locate,
                        onOpenSettings: _openSettings,
                      ),
                    ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: state.isLocating
                                  ? null
                                  : () => unawaited(_cubit.locate()),
                              icon: const Icon(Icons.my_location_rounded),
                              label: Text(l10n.requestMapUseCurrent),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: state.selected == null
                                  ? null
                                  : _confirm,
                              icon: const Icon(Icons.check_rounded),
                              label: Text(l10n.requestMapConfirm),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LocationIssueCard extends StatelessWidget {
  const _LocationIssueCard({
    required this.state,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final LocationPickerState state;
  final VoidCallback onRetry;
  final ValueChanged<LocationSettingsTarget> onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final (title, body, action, target) = switch (state.status) {
      LocationPickerStatus.servicesDisabled => (
        l10n.requestMapServicesTitle,
        l10n.requestMapServicesBody,
        l10n.requestMapOpenSettings,
        LocationSettingsTarget.location,
      ),
      LocationPickerStatus.permissionDeniedForever => (
        l10n.requestMapPermissionTitle,
        l10n.requestMapPermissionBody,
        l10n.requestMapOpenSettings,
        LocationSettingsTarget.app,
      ),
      LocationPickerStatus.permissionDenied => (
        l10n.requestMapPermissionTitle,
        l10n.requestMapPermissionBody,
        l10n.requestMapTryAgain,
        null,
      ),
      _ => (
        l10n.requestMapUnavailable,
        l10n.requestMapUnavailable,
        l10n.requestMapTryAgain,
        null,
      ),
    };

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 20.r,
            color: colors.onTertiaryContainer,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onTertiaryContainer,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onTertiaryContainer,
                  ),
                ),
                SizedBox(height: 4.h),
                TextButton(
                  onPressed: target == null
                      ? onRetry
                      : () => onOpenSettings(target),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onTertiaryContainer,
                  ),
                  child: Text(action),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
