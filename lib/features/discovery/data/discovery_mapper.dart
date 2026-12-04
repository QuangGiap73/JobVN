import '../../home/data/home_mapper.dart';
import '../domain/search_models.dart';

abstract final class DiscoveryMapper {
  static JobSearchResult searchResult(Map<String, dynamic> json) =>
      JobSearchResult(
        items: _maps(
          json['items'],
        ).map(HomeMapper.jobCard).toList(growable: false),
        total: _integer(json['total']),
        page: _integer(json['page'], fallback: 1),
        limit: _integer(json['limit'], fallback: 20),
        totalPages: _integer(json['totalPages'], fallback: 1),
      );

  static List<String> suggestions(Map<String, dynamic> json) {
    final raw = json['items'];
    if (raw is! List) return const [];
    return raw
        .map((item) => '$item'.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static List<ProvinceArea> provinces(List<Map<String, dynamic>> items) => items
      .map(
        (json) => ProvinceArea(
          code: _string(json['code']) ?? '',
          name: _string(json['name']) ?? '',
        ),
      )
      .where((item) => item.code.isNotEmpty && item.name.isNotEmpty)
      .toList(growable: false);

  static List<JobCategory> categories(List<Map<String, dynamic>> items) => items
      .map(
        (json) => JobCategory(
          id: _string(json['id']) ?? '',
          name: _string(json['name']) ?? '',
        ),
      )
      .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
      .toList(growable: false);

  static List<Map<String, dynamic>> _maps(Object? value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false)
      : const [];

  static String? _string(Object? value) {
    if (value == null) return null;
    final text = '$value'.trim();
    return text.isEmpty ? null : text;
  }

  static int _integer(Object? value, {int fallback = 0}) => switch (value) {
    int number => number,
    num number => number.toInt(),
    _ => int.tryParse('$value') ?? fallback,
  };
}
