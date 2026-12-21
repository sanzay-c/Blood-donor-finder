import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';

/// Filters available for the Nearby Requests section.
enum NearbyFilter { all, urgentOrCritical, canDonateTo }

/// Applies [filter] to [requests] using precomputed compatible request ids.
List<NearbyRequest> applyNearbyFilter({
  required List<NearbyRequest> requests,
  required NearbyFilter filter,
  required Set<String> compatibleRequestIds,
}) {
  return switch (filter) {
    NearbyFilter.all => List.unmodifiable(requests),
    NearbyFilter.urgentOrCritical => List.unmodifiable(
      requests.where((request) => request.isUrgentOrCritical),
    ),
    NearbyFilter.canDonateTo => List.unmodifiable(
      requests.where(
        (request) => compatibleRequestIds.contains(request.id),
      ),
    ),
  };
}
