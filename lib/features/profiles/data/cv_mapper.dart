import '../domain/cv.dart';

abstract final class CvMapper {
  static CvItem item(Map<String, dynamic> json) => CvItem(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    contentType: json['contentType']?.toString() ?? '',
    sizeBytes: _int(json['sizeBytes']),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
  );

  static CvPage page(Map<String, dynamic> json) => CvPage(
    items: json['items'] is List
        ? (json['items'] as List)
              .whereType<Map>()
              .map((value) => item(Map<String, dynamic>.from(value)))
              .toList(growable: false)
        : const [],
    total: _int(json['total']),
    page: _int(json['page']),
    totalPages: _int(json['totalPages']),
  );

  static UploadTicket ticket(Map<String, dynamic> json) => UploadTicket(
    fileKey: json['fileKey']?.toString() ?? '',
    uploadUrl: json['uploadUrl']?.toString() ?? '',
    headers: json['headers'] is Map
        ? Map<String, String>.from(
            (json['headers'] as Map).map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            ),
          )
        : const {},
  );

  static int _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? 0;
}
