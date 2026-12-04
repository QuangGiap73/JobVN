import '../domain/job_map_models.dart';

abstract final class JobMapMapper {
  static JobMapResult result(Map<String, dynamic> json) => JobMapResult(
    total: _int(json['total']),
    mapPointCount: _int(json['mapPointCount']),
    points: _maps(json['points'])
        .map(
          (item) => JobMapPoint(
            id: '${item['id']}',
            latitude: _double(item['lat']),
            longitude: _double(item['lng']),
            categoryName: _string(item['categoryName']),
            distanceKm: _nullableDouble(item['distanceKm']),
          ),
        )
        .toList(growable: false),
    clusters: _maps(json['clusters'])
        .map(
          (item) => JobMapCluster(
            latitude: _double(item['lat']),
            longitude: _double(item['lng']),
            count: _int(item['count']),
            minLatitude: _double(item['minLat']),
            minLongitude: _double(item['minLng']),
            maxLatitude: _double(item['maxLat']),
            maxLongitude: _double(item['maxLng']),
          ),
        )
        .toList(growable: false),
  );

  static List<Map<String, dynamic>> _maps(Object? value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false)
      : const [];
  static String? _string(Object? value) {
    final text = value == null ? '' : '$value'.trim();
    return text.isEmpty ? null : text;
  }

  static int _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? 0;
  static double _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
  static double? _nullableDouble(Object? value) => value == null
      ? null
      : value is num
      ? value.toDouble()
      : double.tryParse('$value');
}
