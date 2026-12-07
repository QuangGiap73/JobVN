class MapViewport {
  const MapViewport({
    required this.minLatitude,
    required this.minLongitude,
    required this.maxLatitude,
    required this.maxLongitude,
    required this.zoom,
  });

  final double minLatitude;
  final double minLongitude;
  final double maxLatitude;
  final double maxLongitude;
  final double zoom;

  String get bbox => '$minLongitude,$minLatitude,$maxLongitude,$maxLatitude';
}

class JobMapPoint {
  const JobMapPoint({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.categoryName,
    this.distanceKm,
  });
  final String id;
  final double latitude;
  final double longitude;
  final String? categoryName;
  final double? distanceKm;
}

class JobMapCluster {
  const JobMapCluster({
    required this.latitude,
    required this.longitude,
    required this.count,
    required this.minLatitude,
    required this.minLongitude,
    required this.maxLatitude,
    required this.maxLongitude,
  });
  final double latitude;
  final double longitude;
  final int count;
  final double minLatitude;
  final double minLongitude;
  final double maxLatitude;
  final double maxLongitude;
}

class JobMapResult {
  const JobMapResult({
    required this.total,
    required this.mapPointCount,
    required this.points,
    required this.clusters,
  });
  final int total;
  final int mapPointCount;
  final List<JobMapPoint> points;
  final List<JobMapCluster> clusters;
}

class JobMapQuery {
  static const supportedRadiusKm = <int>[1, 3, 5, 10];

  const JobMapQuery({
    required this.viewport,
    this.keyword,
    this.latitude,
    this.longitude,
    this.radiusKm = 5,
  });
  final MapViewport viewport;
  final String? keyword;
  final double? latitude;
  final double? longitude;
  final int radiusKm;

  Map<String, dynamic> toQueryParameters() => {
    'bbox': viewport.bbox,
    'zoom': viewport.zoom.round().clamp(0, 22).toString(),
    if (keyword?.trim().isNotEmpty == true) 'q': keyword!.trim(),
    if (latitude != null && longitude != null) ...{
      'lat': '$latitude',
      'lng': '$longitude',
      'radiusKm': '$radiusKm',
    },
  };
}
