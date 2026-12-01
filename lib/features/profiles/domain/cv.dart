class CvItem {
  const CvItem({
    required this.id,
    required this.name,
    required this.contentType,
    required this.sizeBytes,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String contentType;
  final int sizeBytes;
  final DateTime? createdAt;
}

class CvPage {
  const CvPage({
    required this.items,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<CvItem> items;
  final int total;
  final int page;
  final int totalPages;
}

class UploadTicket {
  const UploadTicket({
    required this.fileKey,
    required this.uploadUrl,
    required this.headers,
  });

  final String fileKey;
  final String uploadUrl;
  final Map<String, String> headers;
}
