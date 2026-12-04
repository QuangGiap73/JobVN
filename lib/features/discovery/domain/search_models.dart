import '../../home/domain/home_models.dart';

class ProvinceArea {
  const ProvinceArea({required this.code, required this.name});

  final String code;
  final String name;
}

class JobCategory {
  const JobCategory({required this.id, required this.name});

  final String id;
  final String name;
}

enum SearchSort {
  defaultSort('DEFAULT'),
  newest('NEWEST'),
  distanceAsc('DISTANCE_ASC'),
  wageAsc('WAGE_ASC'),
  wageDesc('WAGE_DESC');

  const SearchSort(this.apiValue);
  final String apiValue;
}

enum SearchLocationMode { all, currentLocation, province }

class SearchLocationSelection {
  const SearchLocationSelection({
    required this.mode,
    this.provinceCode,
    this.provinceName,
    this.latitude,
    this.longitude,
  });

  const SearchLocationSelection.all({this.latitude, this.longitude})
    : mode = SearchLocationMode.all,
      provinceCode = null,
      provinceName = null;

  const SearchLocationSelection.currentLocation({
    required double this.latitude,
    required double this.longitude,
  }) : mode = SearchLocationMode.currentLocation,
       provinceCode = null,
       provinceName = null;

  const SearchLocationSelection.province({
    required String this.provinceCode,
    required String this.provinceName,
  }) : mode = SearchLocationMode.province,
       latitude = null,
       longitude = null;

  final SearchLocationMode mode;
  final String? provinceCode;
  final String? provinceName;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;

  String? get displayLabel => switch (mode) {
    SearchLocationMode.all => null,
    SearchLocationMode.currentLocation => 'Vị trí hiện tại của bạn',
    SearchLocationMode.province => provinceName,
  };
}

class JobSearchQuery {
  const JobSearchQuery({
    this.q,
    this.location = const SearchLocationSelection.all(),
    this.categoryId,
    this.workTypes = const [],
    this.termType,
    this.urgent,
    this.wageUnit,
    this.radiusKm,
    this.sort = SearchSort.defaultSort,
    this.group,
    this.page = 1,
    this.limit = 20,
  });

  final String? q;
  final SearchLocationSelection location;
  final String? categoryId;
  final List<JobWorkType> workTypes;
  final JobTermType? termType;
  final bool? urgent;
  final WageUnit? wageUnit;
  final int? radiusKm;
  final SearchSort sort;
  final HomeGroupKey? group;
  final int page;
  final int limit;

  Map<String, dynamic> toQueryParameters() {
    final trimmedQ = q?.trim();
    final hasCoords = location.hasCoordinates;
    final effectiveSort = sort == SearchSort.distanceAsc && !hasCoords
        ? SearchSort.defaultSort
        : (sort == SearchSort.wageAsc || sort == SearchSort.wageDesc) &&
              wageUnit == null
        ? SearchSort.defaultSort
        : sort;

    return <String, dynamic>{
      if (trimmedQ != null && trimmedQ.isNotEmpty) 'q': trimmedQ,
      if (location.provinceCode != null) 'provinceCode': location.provinceCode!,
      if (hasCoords) 'lat': '${location.latitude}',
      if (hasCoords) 'lng': '${location.longitude}',
      if (hasCoords && radiusKm != null) 'radiusKm': '$radiusKm',
      if (categoryId != null && categoryId!.isNotEmpty)
        'categoryId': categoryId!,
      if (workTypes.isNotEmpty)
        'workTypes': workTypes.map((e) => e.apiValue).toList(growable: false),
      if (termType != null && termType != JobTermType.unknown)
        'termType': termType!.apiValue,
      if (urgent != null) 'urgent': '$urgent',
      if (wageUnit != null && wageUnit != WageUnit.unknown)
        'wageUnit': wageUnit!.apiValue,
      if (effectiveSort != SearchSort.defaultSort)
        'sort': effectiveSort.apiValue,
      if (group != null && group != HomeGroupKey.unknown)
        'group': group!.apiValue,
      'page': '$page',
      'limit': '$limit',
    };
  }
}

class JobSearchResult {
  const JobSearchResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  final List<JobCard> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

String normalizeSearchText(String input) {
  const accents =
      'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
      'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
  const plain =
      'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
      'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
  final buffer = StringBuffer();
  for (final rune in input.trim().toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final index = accents.indexOf(char);
    buffer.write(index >= 0 ? plain[index] : char);
  }
  return buffer.toString();
}
