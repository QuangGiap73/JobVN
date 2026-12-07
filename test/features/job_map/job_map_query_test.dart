import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/job_map/domain/job_map_models.dart';

void main() {
  test('supports all map radii exposed by the API', () {
    expect(JobMapQuery.supportedRadiusKm, [1, 3, 5, 10]);

    const query = JobMapQuery(
      viewport: MapViewport(
        minLatitude: 10.75,
        minLongitude: 106.68,
        maxLatitude: 10.80,
        maxLongitude: 106.72,
        zoom: 13,
      ),
      latitude: 10.7769,
      longitude: 106.7009,
      radiusKm: 3,
    );

    expect(query.toQueryParameters()['radiusKm'], '3');
  });
}
