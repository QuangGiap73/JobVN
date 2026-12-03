import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../profiles/domain/cv.dart';
import '../../domain/application_form.dart';
import '../state/apply_job_state.dart';

const applyPurple = Color(0xFF6155F5);
const applyText = Color(0xFF1A1A1A);
const applyErrorRed = Color(0xFFFF4848);

class ApplyJobSummaryCard extends StatelessWidget {
  const ApplyJobSummaryCard({super.key, required this.job});
  final ApplicationJobSummary job;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .88),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0x141A1A1A)),
    ),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x141A1A1A)),
          ),
          child: job.employerLogoUrl?.isNotEmpty == true
              ? Image.network(
                  job.employerLogoUrl!,
                  fit: BoxFit.cover,
                  cacheWidth: 144,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.business_outlined, color: applyPurple),
                )
              : const Icon(Icons.business_outlined, color: applyPurple),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: applyText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                job.employerName ?? 'Nhà tuyển dụng',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: Color(0xB31A1A1A),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ApplyLabeledTextField extends StatelessWidget {
  const ApplyLabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hintText,
    this.requiredField = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.errorText,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final bool requiredField;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final borderColor = hasError ? applyErrorRed : const Color(0x241A1A1A);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (requiredField)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: applyErrorRed),
                ),
            ],
          ),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: applyText,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          onChanged: onChanged,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: applyText,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor: Colors.white.withValues(alpha: .88),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: hasError ? applyErrorRed : applyPurple,
                width: 1.4,
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: applyErrorRed,
            ),
          ),
        ],
      ],
    );
  }
}

class ApplyCvCard extends StatelessWidget {
  const ApplyCvCard({
    super.key,
    required this.state,
    required this.savedCvs,
    required this.onModeChanged,
    required this.onPickFile,
    required this.onClearPickedFile,
    required this.onSelectExistingCv,
  });

  final ApplyJobState state;
  final List<CvItem> savedCvs;
  final ValueChanged<CvSourceMode> onModeChanged;
  final VoidCallback onPickFile;
  final VoidCallback onClearPickedFile;
  final ValueChanged<String> onSelectExistingCv;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .88),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0x141A1A1A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CvModeHeader(
          selected: state.cvSourceMode == CvSourceMode.uploadFromDevice,
          title: 'Tải CV lên từ điện thoại',
          onTap: () => onModeChanged(CvSourceMode.uploadFromDevice),
        ),
        if (state.cvSourceMode == CvSourceMode.uploadFromDevice) ...[
          const SizedBox(height: 12),
          _ApplyDashedUploadBox(
            fileName: state.pickedFileName,
            fileSizeBytes: state.pickedFileSizeBytes,
            isUploading: state.status == ApplyJobStatus.uploadingCv,
            uploadProgress: state.uploadProgress,
            onTap: state.isBusy ? null : onPickFile,
            onClear: state.isBusy ? null : onClearPickedFile,
          ),
        ],
        if (savedCvs.isNotEmpty) ...[
          const SizedBox(height: 14),
          _CvModeHeader(
            selected: state.cvSourceMode == CvSourceMode.existingCv,
            title: 'Chọn CV có sẵn (${savedCvs.length})',
            onTap: () => onModeChanged(CvSourceMode.existingCv),
          ),
          if (state.cvSourceMode == CvSourceMode.existingCv) ...[
            const SizedBox(height: 10),
            for (final item in savedCvs) ...[
              _ExistingCvTile(
                item: item,
                selected: state.selectedExistingCvId == item.id,
                onTap: state.isBusy ? null : () => onSelectExistingCv(item.id),
              ),
              if (item != savedCvs.last) const SizedBox(height: 8),
            ],
          ],
        ],
      ],
    ),
  );
}

class _CvModeHeader extends StatelessWidget {
  const _CvModeHeader({
    required this.selected,
    required this.title,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? applyPurple : const Color(0x661A1A1A),
                width: 1.8,
              ),
            ),
            child: selected
                ? const DecoratedBox(
                    decoration: BoxDecoration(
                      color: applyPurple,
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: applyText,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ApplyDashedUploadBox extends StatelessWidget {
  const _ApplyDashedUploadBox({
    required this.fileName,
    required this.fileSizeBytes,
    required this.isUploading,
    required this.uploadProgress,
    required this.onTap,
    required this.onClear,
  });

  final String? fileName;
  final int? fileSizeBytes;
  final bool isUploading;
  final double uploadProgress;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: CustomPaint(
        painter: _DashedRoundedPainter(
          color: const Color(0xFF8177FF),
          radius: 16,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.ios_share_rounded, size: 36, color: applyPurple),
              const SizedBox(height: 8),
              if (fileName == null) ...[
                const Text(
                  'Nhấn để tải lên',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: applyText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Hỗ trợ định dạng .doc, .docx, pdf có kích thước dưới 5MB',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    height: 1.3,
                    color: Color(0x991A1A1A),
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        fileName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: applyText,
                        ),
                      ),
                    ),
                    if (onClear != null) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: onClear,
                        borderRadius: BorderRadius.circular(12),
                        child: const Padding(
                          padding: EdgeInsets.all(2),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Color(0x991A1A1A),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (fileSizeBytes != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${_formatBytes(fileSizeBytes!)} • Nhấn để chọn file khác',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      color: Color(0x991A1A1A),
                    ),
                  ),
                ],
                if (isUploading) ...[
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: uploadProgress,
                    color: applyPurple,
                    backgroundColor: const Color(0x1A6155F5),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    ),
  );

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _ExistingCvTile extends StatelessWidget {
  const _ExistingCvTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final CvItem item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? const Color(0x126155F5) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? applyPurple : const Color(0x1F1A1A1A),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.description_outlined,
            size: 20,
            color: selected ? applyPurple : const Color(0x991A1A1A),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: applyText,
              ),
            ),
          ),
          if (selected)
            const Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: applyPurple,
            ),
        ],
      ),
    ),
  );
}

class ApplyBottomBar extends StatefulWidget {
  const ApplyBottomBar({
    super.key,
    required this.consent,
    required this.consentError,
    required this.isBusy,
    required this.statusLabel,
    required this.onToggleConsent,
    required this.onShowAgreement,
    required this.onSubmit,
  });

  final bool consent;
  final String? consentError;
  final bool isBusy;
  final String statusLabel;
  final ValueChanged<bool> onToggleConsent;
  final VoidCallback onShowAgreement;
  final VoidCallback onSubmit;

  @override
  State<ApplyBottomBar> createState() => _ApplyBottomBarState();
}

class _ApplyBottomBarState extends State<ApplyBottomBar> {
  late final TapGestureRecognizer _agreementRecognizer;

  @override
  void initState() {
    super.initState();
    _agreementRecognizer = TapGestureRecognizer()
      ..onTap = widget.onShowAgreement;
  }

  @override
  void dispose() {
    _agreementRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .82),
        border: const Border(top: BorderSide(color: Color(0x66FFFFFF))),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: widget.consent,
                    activeColor: applyPurple,
                    side: BorderSide(
                      color: widget.consentError != null
                          ? applyErrorRed
                          : const Color(0x661A1A1A),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    onChanged: widget.isBusy
                        ? null
                        : (value) => widget.onToggleConsent(value ?? false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'Tôi đã đọc và đồng ý với ',
                      children: [
                        TextSpan(
                          text: 'Thỏa thuận sử dụng dữ liệu cá nhân',
                          recognizer: _agreementRecognizer,
                          style: const TextStyle(
                            color: applyPurple,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const TextSpan(text: ' giữa tôi và nhà tuyển dụng.'),
                      ],
                    ),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      height: 1.35,
                      color: Color(0xCC1A1A1A),
                    ),
                  ),
                ),
              ],
            ),
            if (widget.consentError != null) ...[
              const SizedBox(height: 4),
              Text(
                widget.consentError!,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: applyErrorRed,
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: widget.isBusy ? null : widget.onSubmit,
                style: FilledButton.styleFrom(
                  backgroundColor: applyPurple,
                  disabledBackgroundColor: const Color(0x996155F5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: widget.isBusy
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            widget.statusLabel,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : const Text(
                        'Ứng tuyển',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DashedRoundedPainter extends CustomPainter {
  _DashedRoundedPainter({required this.color, required this.radius});
  final Color color;
  final double radius;

  Size? _cachedSize;
  Path? _cachedPath;

  @override
  void paint(Canvas canvas, Size size) {
    if (_cachedSize != size || _cachedPath == null) {
      final base = Path()
        ..addRRect(
          RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
        );
      final dashed = Path();
      for (final metric in base.computeMetrics()) {
        var distance = 0.0;
        while (distance < metric.length) {
          dashed.addPath(
            metric.extractPath(
              distance,
              (distance + 4).clamp(0, metric.length),
            ),
            Offset.zero,
          );
          distance += 7;
        }
      }
      _cachedSize = size;
      _cachedPath = dashed;
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(_cachedPath!, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
