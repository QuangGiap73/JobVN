import '../../home/data/home_mapper.dart';
import '../domain/saved_job.dart';

abstract final class SavedJobsMapper {
  static SavedJobsPageData page(Map<String, dynamic> json) => SavedJobsPageData(
    items: _maps(json['items']).map(item).toList(growable: false),
    total: _int(json['total']),
    page: _int(json['page']),
    limit: _int(json['limit']),
    totalPages: _int(json['totalPages']),
  );

  static SavedJob item(Map<String, dynamic> json) {
    final rawJob = json['job'];
    return SavedJob(
      jobId: json['jobId']?.toString() ?? '',
      savedAt:
          DateTime.tryParse(json['savedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      availability: SavedJobAvailability.fromApi(json['availability']),
      job: rawJob is Map
          ? HomeMapper.jobCard(
              Map<String, dynamic>.from(rawJob),
            ).copyWith(saved: true)
          : null,
    );
  }

  static List<Map<String, dynamic>> _maps(Object? value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false)
      : const [];

  static int _int(Object? value) => switch (value) {
    num number => number.toInt(),
    _ => int.tryParse(value?.toString() ?? '') ?? 0,
  };
}
