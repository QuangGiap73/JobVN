import 'search_location.dart';

abstract interface class LocationRepository {
  Future<SearchLocation> getCurrentLocation();
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();
}
