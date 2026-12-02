import 'package:geolocator/geolocator.dart';

import '../domain/location_repository.dart';
import '../domain/search_location.dart';

class LocationRepositoryImpl implements LocationRepository {
  const LocationRepositoryImpl();

  @override
  Future<SearchLocation> getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const SearchLocation(
          status: SearchLocationStatus.serviceDisabled,
          errorMessage: 'Hãy bật dịch vụ vị trí để xem việc làm gần bạn.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const SearchLocation(
          status: SearchLocationStatus.denied,
          errorMessage: 'Bạn chưa cho phép ứng dụng truy cập vị trí.',
        );
      }
      if (permission == LocationPermission.deniedForever) {
        return const SearchLocation(
          status: SearchLocationStatus.deniedForever,
          errorMessage:
              'Quyền vị trí đã bị từ chối vĩnh viễn. Bạn có thể bật lại trong cài đặt.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return SearchLocation(
        status: SearchLocationStatus.ready,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return const SearchLocation(
        status: SearchLocationStatus.failure,
        errorMessage: 'Không thể lấy vị trí hiện tại. Vui lòng thử lại.',
      );
    }
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
