import 'dart:async';

import 'package:blood_donor_finder/features/auth/data/dev/dev_dummy_auth.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/matching/domain/constants/matching_constants.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';

/// Dev-only in-memory store so created requests and matching progress work.
class DevDummyRequestStore {
  final List<MyOpenRequest> _requests = [];
  final Map<String, SearchProgress> _progress = {};
  final Map<String, RequestDetail> _details = {};
  final StreamController<SearchProgress> _changes =
      StreamController<SearchProgress>.broadcast();
  int _nextId = 0;

  List<MyOpenRequest> get openRequests => List.unmodifiable(_requests);

  String add(NewRequestDraft draft) {
    final now = DateTime.now();
    final id = 'dev-request-${now.microsecondsSinceEpoch}-${_nextId++}';
    final bloodGroup = draft.patientBloodGroup;
    if (bloodGroup != null) {
      final neededBy = draft.neededBy ?? now.add(const Duration(hours: 3));
      final expiresAt = neededBy.add(MatchingConstants.devExpiryGrace);
      final progress = SearchProgress(
        requestId: id,
        status: RequestStatus.open,
        patientBloodGroup: bloodGroup,
        units: draft.units,
        hospitalName: draft.hospitalName.trim(),
        urgency: draft.urgency,
        neededBy: neededBy,
        radiusKm: MatchingConstants.initialRadiusKm,
        notifiedCount: 1,
        acceptedCount: 1,
        declinedCount: 0,
        donatedCount: 0,
        lastBatchAt: now,
        nextBatchAt: now.add(MatchingConstants.batchInterval),
        expiresAt: expiresAt,
      );
      final detail = RequestDetail(
        id: id,
        requesterId: DevDummyAuthRepository.userId,
        patientBloodGroup: bloodGroup,
        units: draft.units,
        hospitalName: draft.hospitalName.trim(),
        latitude: draft.latitude ?? RequestConstants.fallbackMapLatitude,
        longitude: draft.longitude ?? RequestConstants.fallbackMapLongitude,
        urgency: draft.urgency,
        neededBy: neededBy,
        note: draft.note.trim().isEmpty ? null : draft.note.trim(),
        status: RequestStatus.open,
        searchRadiusKm: MatchingConstants.initialRadiusKm,
        createdAt: now,
        closedAt: null,
        expiresAt: expiresAt,
        matches: [
          MatchSummary(
            id: 'dev-match-$id',
            status: MatchStatus.accepted,
            notifiedAt: now,
            respondedAt: now,
          ),
        ],
      );
      _requests.insert(
        0,
        MyOpenRequest(
          id: id,
          patientBloodGroup: bloodGroup,
          units: draft.units,
          hospitalName: draft.hospitalName.trim(),
          neededBy: neededBy,
        ),
      );
      _progress[id] = progress;
      _details[id] = detail;
      _changes.add(progress);
    }
    return id;
  }

  SearchProgress? progressFor(String id) => _progress[id];

  RequestDetail? detailFor(String id) => _details[id];

  ({String requestId, String hospitalName, BloodGroup bloodGroup})? markDonated(
    String matchId,
  ) {
    for (final entry in _details.entries) {
      final detail = entry.value;
      if (detail.status != RequestStatus.open) {
        continue;
      }
      final index = detail.matches.indexWhere((match) => match.id == matchId);
      if (index < 0) {
        continue;
      }
      final match = detail.matches[index];
      if (match.status != MatchStatus.accepted) {
        return null;
      }
      final now = DateTime.now();
      final matches = [...detail.matches];
      matches[index] = MatchSummary(
        id: match.id,
        status: MatchStatus.donated,
        notifiedAt: match.notifiedAt,
        respondedAt: match.respondedAt ?? now,
      );
      final donatedCount = matches
          .where((item) => item.status == MatchStatus.donated)
          .length;
      final fulfilled = donatedCount >= detail.units;
      _details[entry.key] = detail.copyWith(
        matches: List.unmodifiable(matches),
        status: fulfilled ? RequestStatus.fulfilled : null,
        closedAt: fulfilled ? now : null,
      );
      if (fulfilled) {
        _requests.removeWhere((request) => request.id == entry.key);
        final progress = _progress[entry.key];
        if (progress != null && progress.isOpen) {
          final updated = progress.copyWith(status: RequestStatus.fulfilled);
          _progress[entry.key] = updated;
          _changes.add(updated);
        }
      }
      return (
        requestId: entry.key,
        hospitalName: detail.hospitalName,
        bloodGroup: detail.patientBloodGroup,
      );
    }
    return null;
  }

  RequestPageResult myRequests({
    required RequestFilter filter,
    required int page,
  }) {
    final details = _details.values.where((detail) {
      return switch (filter) {
        RequestFilter.all => true,
        RequestFilter.open => detail.status == RequestStatus.open,
        RequestFilter.completed => detail.status == RequestStatus.fulfilled,
        RequestFilter.closed =>
          detail.status == RequestStatus.cancelled ||
              detail.status == RequestStatus.expired,
      };
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final from = page * RequestConstants.myRequestsPageSize;
    final to = from + RequestConstants.myRequestsPageSize;
    final pageItems = from >= details.length
        ? const <RequestDetail>[]
        : details.sublist(from, to > details.length ? details.length : to);
    return RequestPageResult(
      items: List.unmodifiable(pageItems.map(_toSummary)),
      hasMore: to < details.length,
    );
  }

  Stream<SearchProgress> watchProgress(String id) async* {
    final current = _progress[id];
    if (current != null) {
      yield current;
    }
    yield* _changes.stream.where((progress) => progress.requestId == id);
  }

  bool closeProgress(String id, {required RequestStatus status}) {
    final current = _progress[id];
    if (current == null || !current.isOpen) {
      return false;
    }
    if (status != RequestStatus.cancelled &&
        status != RequestStatus.fulfilled) {
      return false;
    }
    final now = DateTime.now();
    final updated = current.copyWith(status: status);
    _progress[id] = updated;
    final detail = _details[id];
    if (detail != null) {
      _details[id] = detail.copyWith(status: status, closedAt: now);
    }
    _requests.removeWhere((request) => request.id == id);
    _changes.add(updated);
    return true;
  }

  RequestSummary _toSummary(RequestDetail detail) {
    return RequestSummary(
      id: detail.id,
      patientBloodGroup: detail.patientBloodGroup,
      units: detail.units,
      hospitalName: detail.hospitalName,
      urgency: detail.urgency,
      neededBy: detail.neededBy,
      status: detail.status,
      createdAt: detail.createdAt,
      closedAt: detail.closedAt,
      expiresAt: detail.expiresAt,
      acceptedCount: detail.matches
          .where((match) => match.status == MatchStatus.accepted)
          .length,
      donatedCount: detail.donatedCount,
    );
  }
}
