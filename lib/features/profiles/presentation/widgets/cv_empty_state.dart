import 'package:flutter/material.dart';

class CvEmptyState extends StatelessWidget {
  const CvEmptyState({required this.onUpload, super.key});
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedBorderPainter(color: const Color(0xFF8177FF), radius: 20),
    child: SizedBox(
      width: double.infinity,
      height: 150,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.cloud_download_outlined,
            size: 42,
            color: Color(0x66917F8E),
          ),
          const SizedBox(height: 8),
          const Text(
            'Chưa có CV nào được tải lên',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0x80917F8E),
            ),
          ),
          const SizedBox(height: 11),
          SizedBox(
            width: 202,
            height: 42,
            child: FilledButton.icon(
              onPressed: onUpload,
              icon: const Icon(Icons.ios_share_rounded, size: 22),
              label: const Text('Tải CV lên'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6155F5),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class DashedUploadBox extends StatelessWidget {
  const DashedUploadBox({
    required this.onTap,
    required this.hasError,
    required this.fileName,
    super.key,
  });

  final VoidCallback onTap;
  final bool hasError;
  final String? fileName;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: CustomPaint(
      painter: _DashedBorderPainter(
        color: hasError ? const Color(0xFFFF4848) : const Color(0xFF8177FF),
        radius: 20,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 138,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.ios_share_rounded,
              size: 42,
              color: Color(0xFF6155F5),
            ),
            const SizedBox(height: 8),
            Text(
              fileName ?? 'Nhấn để tải lên',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 7),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                'Hỗ trợ định dạng .doc, .docx, pdf có kích thước dưới 5MB',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  height: 1.25,
                  color: Color(0x991A1A1A),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, (distance + 3).clamp(0, metric.length)),
          paint,
        );
        distance += 6;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
