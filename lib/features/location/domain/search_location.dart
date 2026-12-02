enum SearchLocationStatus {
  ready,
  serviceDisabled,
  denied,
  deniedForever,
  failure,
}

class SearchLocation {
  const SearchLocation({
    required this.status,
    this.latitude,
    this.longitude,
    this.errorMessage,
  });

  final SearchLocationStatus status;
  final double? latitude;
  final double? longitude;
  final String? errorMessage;

  bool get hasCoordinates =>
      status == SearchLocationStatus.ready &&
      latitude != null &&
      longitude != null;
}
