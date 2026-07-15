import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/device_location_model.dart';

class DeviceLocationService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String _tableName = 'device_locations';
  static const List<String> _equipmentIdColumns = [
    'equipment_id',
    'equipmentid',
    'equipmentId',
    'device_id',
    'deviceid',
    'deviceId',
    'equipment',
    'asset_id',
    'assetid',
    'assetId',
    'vehicle_id',
    'vehicleid',
  ];

  Future<DeviceLocation?> getLatestEquipmentLocation(int equipmentId, {String? equipmentDeviceId}) async {
    if (equipmentDeviceId != null && equipmentDeviceId.trim().isNotEmpty) {
      final location = await _fetchLatestLocationByColumn('device_id', equipmentDeviceId.trim());
      if (location != null) {
        return location;
      }
    }

    for (final candidate in _equipmentIdColumns) {
      final dynamic value = candidate.toLowerCase() == 'device_id' && equipmentDeviceId != null && equipmentDeviceId.trim().isNotEmpty
          ? equipmentDeviceId.trim()
          : equipmentId;

      final location = await _fetchLatestLocationByColumn(candidate, value);
      if (location != null) {
        return location;
      }
    }

    return await _fetchLatestLocationFallback(equipmentId);
  }

  Future<DeviceLocation?> _fetchLatestLocationByColumn(String column, dynamic value) async {
    const timestampCandidates = ['updated_at', 'created_at', 'recorded_at'];
    for (final orderByField in timestampCandidates) {
      try {
        final response = await _supabase
            .from(_tableName)
            .select()
            .eq(column, value)
            .order(orderByField, ascending: false)
            .limit(1)
            .maybeSingle();

        if (response != null) {
          return DeviceLocation.fromJson(response);
        }
      } catch (_) {
        // ignore failures and continue
      }

      if (column.toLowerCase() == 'device_id' && value is String) {
        try {
          final response = await _supabase
              .from(_tableName)
              .select()
              .ilike(column, '%$value%')
              .order(orderByField, ascending: false)
              .limit(1)
              .maybeSingle();

          if (response != null) {
            return DeviceLocation.fromJson(response);
          }
        } catch (_) {
          // ignore failures and continue
        }
      }
    }

    return null;
  }

  Future<DeviceLocation?> _fetchLatestLocationFallback(int equipmentId) async {
    final response = await _supabase
        .from(_tableName)
        .select()
        .limit(200);

    final rows = (response as List).whereType<Map<String, dynamic>>();
    final matched = rows
        .where((row) => _matchEquipmentId(row, equipmentId))
        .map(DeviceLocation.tryFromJson)
        .whereType<DeviceLocation>()
        .toList();

    if (matched.isEmpty) {
      return null;
    }

    matched.sort((a, b) {
      final aTime = a.recordedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.recordedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return matched.first;
  }

  bool _matchEquipmentId(Map row, int equipmentId) {
    for (final entry in row.entries) {
      final key = entry.key.toString().toLowerCase();
      if (!_equipmentIdColumns.contains(key)) {
        continue;
      }

      final value = entry.value;
      if (value == equipmentId || value?.toString() == equipmentId.toString()) {
        return true;
      }

      if (key == 'device_id' && value is String && value.contains(equipmentId.toString())) {
        return true;
      }
    }
    return false;
  }
}
