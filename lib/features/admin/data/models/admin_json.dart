Map<String, dynamic>? readJsonMap(Object? raw) {
  if (raw is Map) {
    return Map<String, dynamic>.from(raw);
  }
  return null;
}

Map<String, dynamic>? readChildMap(
  Map<String, dynamic> map,
  List<String> keys,
) {
  for (final key in keys) {
    final child = readJsonMap(map[key]);
    if (child != null) {
      return child;
    }
  }
  return null;
}

Object? readField(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    if (map.containsKey(key)) {
      final value = map[key];
      if (value != null) {
        return value;
      }
    }
  }
  return null;
}

String? readString(Map<String, dynamic> map, List<String> keys) {
  final value = readField(map, keys);
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  if (value is num || value is bool) {
    return value.toString();
  }
  return null;
}

bool? readBool(Map<String, dynamic> map, List<String> keys) {
  final value = readField(map, keys);
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  if (value is String) {
    return switch (value.trim().toLowerCase()) {
      'true' || 't' || 'yes' || 'y' || '1' => true,
      'false' || 'f' || 'no' || 'n' || '0' => false,
      _ => null,
    };
  }
  return null;
}

int? readInt(Map<String, dynamic> map, List<String> keys) {
  final value = readField(map, keys);
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value.trim());
  }
  return null;
}

DateTime? readDate(Map<String, dynamic> map, List<String> keys) {
  final value = readField(map, keys);
  if (value is String) {
    return DateTime.tryParse(value.trim());
  }
  if (value is DateTime) {
    return value;
  }
  return null;
}

Map<String, dynamic> unwrapDetailObject(
  Object? raw, {
  List<String> preferredKeys = const [],
}) {
  final direct = readJsonMap(raw);
  if (direct != null) {
    final preferred = readChildMap(direct, preferredKeys);
    if (preferred != null) {
      return preferred;
    }
    final data = readChildMap(direct, const ['data', 'result']);
    if (data != null) {
      final nested = readChildMap(data, preferredKeys);
      return nested ?? data;
    }
    return direct;
  }
  if (raw is List && raw.isNotEmpty) {
    return unwrapDetailObject(raw.first, preferredKeys: preferredKeys);
  }
  throw const FormatException('Invalid object response');
}

class ParsedPageRows {
  const ParsedPageRows({required this.rows, this.total});

  final List<Map<String, dynamic>> rows;
  final int? total;
}

ParsedPageRows parsePageRows(Object? raw) {
  final rows = <Map<String, dynamic>>[];
  int? total;

  void inspect(Object? value, int depth) {
    if (depth > 4 || value == null) {
      return;
    }
    if (value is List) {
      for (final entry in value) {
        final map = readJsonMap(entry);
        if (map == null) {
          throw const FormatException('Invalid list row');
        }
        rows.add(map);
      }
      return;
    }
    final map = readJsonMap(value);
    if (map == null) {
      throw const FormatException('Invalid page response');
    }
    total ??= readInt(map, const [
      'total',
      'total_count',
      'totalCount',
      'count',
    ]);
    final meta = readChildMap(map, const ['meta', 'pagination']);
    if (meta != null) {
      total ??= readInt(meta, const [
        'total',
        'total_count',
        'totalCount',
        'count',
      ]);
    }
    for (final key in const [
      'items',
      'rows',
      'donors',
      'users',
      'reports',
      'entries',
      'audit',
      'logs',
      'data',
      'result',
    ]) {
      final child = map[key];
      if (child is List || child is Map) {
        inspect(child, depth + 1);
        if (rows.isNotEmpty || child is List) {
          return;
        }
      }
    }
    if (map.containsKey('id')) {
      rows.add(map);
      return;
    }
    if (rows.isEmpty && raw == value) {
      throw const FormatException('Invalid page response');
    }
  }

  inspect(raw, 0);
  return ParsedPageRows(rows: rows, total: total);
}

List<Map<String, dynamic>> parseRows(Object? raw) {
  return parsePageRows(raw).rows;
}
