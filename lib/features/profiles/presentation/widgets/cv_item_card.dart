import 'package:flutter/material.dart';

import '../../domain/cv.dart';

enum CvAction { open, rename, delete }

class CvItemCard extends StatelessWidget {
  const CvItemCard({required this.item, required this.onAction, super.key});

  final CvItem item;
  final ValueChanged<CvAction> onAction;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .45),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0x1A1A1A1A)),
    ),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0x1A6155F5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            _extension(item.contentType),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6155F5),
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_extension(item.contentType)} • ${_size(item.sizeBytes)}${item.createdAt == null ? '' : ' • ${_date(item.createdAt!)}'}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: Color(0x991A1A1A),
                ),
              ),
            ],
          ),
        ),
        PopupMenuButton<CvAction>(
          onSelected: onAction,
          itemBuilder: (_) => const [
            PopupMenuItem(value: CvAction.open, child: Text('Mở CV')),
            PopupMenuItem(value: CvAction.rename, child: Text('Đổi tên')),
            PopupMenuItem(value: CvAction.delete, child: Text('Xóa')),
          ],
        ),
      ],
    ),
  );

  static String _extension(String type) {
    if (type == 'application/pdf') return 'PDF';
    if (type == 'application/msword') return 'DOC';
    return 'DOCX';
  }

  static String _size(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  static String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
