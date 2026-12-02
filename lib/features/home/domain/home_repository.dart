import 'home_models.dart';

class HomeQuery {
  const HomeQuery({this.latitude, this.longitude, this.radiusKm});

  final double? latitude;
  final double? longitude;
  final int? radiusKm;

  bool get hasCoordinates => latitude != null && longitude != null;
}

abstract interface class HomeRepository {
  Future<HomeJobs> getHome(HomeQuery query);
}
