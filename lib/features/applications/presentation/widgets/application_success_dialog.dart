import 'package:flutter/material.dart';

import 'apply_job_widgets.dart';

enum ApplySuccessAction { viewApplication, continueSearching }

class ApplicationSuccessDialog extends StatelessWidget {
  const ApplicationSuccessDialog({
    super.key,
    required this.jobTitle,
    required this.onViewApplication,
    required this.onContinueSearching,
  });

  final String jobTitle;
  final VoidCallback onViewApplication;
  final VoidCallback onContinueSearching;

  static Future<ApplySuccessAction?> show(
    BuildContext context, {
    required String jobTitle,
  }) => showDialog<ApplySuccessAction>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: .48),
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: ApplicationSuccessDialog(
        jobTitle: jobTitle,
        onViewApplication: () =>
            Navigator.of(dialogContext).pop(ApplySuccessAction.viewApplication),
        onContinueSearching: () => Navigator.of(
          dialogContext,
        ).pop(ApplySuccessAction.continueSearching),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 32),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _SuccessMailBadge(),
          const SizedBox(height: 18),
          const Text(
            'Ứng tuyển thành công!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: applyText,
            ),
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              text:
                  'Hồ sơ của bạn đã được gửi thành công đến nhà tuyển dụng cho vị trí ',
              children: [
                TextSpan(
                  text: '$jobTitle.',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: applyText,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w400,
              color: Color(0x991A1A1A),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              onPressed: onViewApplication,
              style: FilledButton.styleFrom(
                backgroundColor: applyPurple,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Xem đơn ứng tuyển',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: TextButton(
              onPressed: onContinueSearching,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFF2F2F5),
                foregroundColor: applyText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.none,
                ),
              ),
              child: const Text('Tiếp tục tìm việc'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SuccessMailBadge extends StatelessWidget {
  const _SuccessMailBadge();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 120,
    height: 58,
    child: CustomPaint(
      painter: const _ConfettiAccentPainter(),
      child: Center(
        child: Container(
          width: 54,
          height: 54,
          decoration: const BoxDecoration(
            color: Color(0xFFE8F7EE),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_outlined,
            size: 27,
            color: Color(0xFF22A447),
          ),
        ),
      ),
    ),
  );
}

class _ConfettiAccentPainter extends CustomPainter {
  const _ConfettiAccentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final green = Paint()
      ..color = const Color(0xFF2FA859)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final orange = Paint()..color = const Color(0xFFF5A623);

    final cy = size.height / 2;

    // Left rays & dot
    canvas.drawLine(Offset(14, cy - 10), Offset(22, cy - 6), green);
    canvas.drawLine(Offset(12, cy + 4), Offset(22, cy + 3), green);
    canvas.drawLine(Offset(15, cy + 16), Offset(23, cy + 11), green);
    canvas.drawCircle(Offset(10, cy - 3), 1.8, orange);
    canvas.drawCircle(Offset(20, cy + 18), 1.5, orange);

    // Right rays & dot
    final rx = size.width;
    canvas.drawLine(Offset(rx - 14, cy - 10), Offset(rx - 22, cy - 6), green);
    canvas.drawLine(Offset(rx - 12, cy + 4), Offset(rx - 22, cy + 3), green);
    canvas.drawLine(Offset(rx - 15, cy + 16), Offset(rx - 23, cy + 11), green);
    canvas.drawCircle(Offset(rx - 10, cy - 3), 1.8, orange);
    canvas.drawCircle(Offset(rx - 20, cy + 18), 1.5, orange);
  }

  @override
  bool shouldRepaint(covariant _ConfettiAccentPainter oldDelegate) => false;
}
