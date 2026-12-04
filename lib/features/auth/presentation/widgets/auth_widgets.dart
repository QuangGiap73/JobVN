import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const authInputTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14,
  fontWeight: FontWeight.w400,
  height: 17 / 14,
  letterSpacing: 0,
  color: Color(0xFF1A1A1A),
);

// =====================================================
// AUTH SCAFFOLD
// =====================================================

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.showBack = false,
    this.contentTopPadding = 56,
  });

  final Widget child;
  final bool showBack;
  final double contentTopPadding;

  static const Color backgroundColor = Color(0xFFF8F9FB);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: backgroundColor,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _AuthBackgroundPainter()),
                ),
              ),
            ),
            SafeArea(
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        16,
                        contentTopPadding,
                        16,
                        30,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: SizedBox(width: double.infinity, child: child),
                      ),
                    ),
                  ),
                  if (showBack)
                    Positioned(
                      left: 4,
                      top: 4,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: Color(0xFF202027),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// AUTH BACKGROUND PAINTER
// =====================================================

class _AuthBackgroundPainter extends CustomPainter {
  const _AuthBackgroundPainter();

  // Theo Figma
  static const double ellipseLeft = -61.94;
  static const double ellipseTop = -55.31;
  static const double ellipseWidth = 467.15;
  static const double ellipseHeight = 188.18;

  // Thị giác Flutter để ra đúng hướng như Figma
  static const double rotationDeg = 15.0;

  // Tinh chỉnh để mềm giống Figma hơn
  static const double blurSigma = 48.0;

  // Màu gốc
  static const Color purpleColor = Color(0xFF5B40FF);
  // Làm sáng nhẹ màu cam hồng để vùng bên phải dịu hơn trên màn hình thật.
  static const Color orangeColor = Color(0xFFFF8A72);

  // ~15% opacity
  static const int layerAlpha = 38;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    const rect = Rect.fromLTWH(
      ellipseLeft,
      ellipseTop,
      ellipseWidth,
      ellipseHeight,
    );

    final center = rect.center;

    final layerBounds = rect.inflate(blurSigma * 4);

    canvas.save();

    canvas.saveLayer(
      layerBounds,
      Paint()
        ..color = const Color.fromARGB(layerAlpha, 255, 255, 255)
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: blurSigma,
          sigmaY: blurSigma,
          tileMode: TileMode.decal,
        ),
    );

    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationDeg * math.pi / 180);
    canvas.translate(-center.dx, -center.dy);

    final paint = Paint()
      ..isAntiAlias = true
      ..shader = const LinearGradient(
        // tím ở trên-trái, cam xuống phải
        begin: Alignment(-0.52, -0.95),
        end: Alignment(0.52, 0.92),
        colors: [purpleColor, orangeColor],
        // tím lan rộng hơn một chút, cam xuống phải mềm hơn
        stops: [0.20, 0.84],
        tileMode: TileMode.clamp,
      ).createShader(rect);

    canvas.drawOval(rect, paint);

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AuthBackgroundPainter oldDelegate) {
    return false;
  }
}

// =====================================================
// AUTH HEADER
// =====================================================

class AuthHeader extends StatelessWidget {
  const AuthHeader(this.title, this.subtitle, {super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontFamily: 'Inter',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.2,
            letterSpacing: 0,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.2,
            letterSpacing: 0,
            color: const Color(0xFF555555),
          ),
        ),
      ],
    );
  }
}

class AuthFlowHeader extends StatelessWidget {
  const AuthFlowHeader({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      GestureDetector(
        onTap: onBack,
        behavior: HitTestBehavior.opaque,
        child: const Padding(
          padding: EdgeInsets.only(right: 7, top: 4, bottom: 4),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: Color(0xFF1A1A1A),
          ),
        ),
      ),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: Color(0xFF1A1A1A),
          ),
        ),
      ),
    ],
  );
}

class BackToLoginLink extends StatelessWidget {
  const BackToLoginLink({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '←',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 1,
                color: Color(0xFF6155F5),
              ),
            ),
            SizedBox(width: 2),
            SkipInkLinkText('Quay lại trang đăng nhập'),
          ],
        ),
      ),
    ),
  );
}

class SkipInkLinkText extends StatelessWidget {
  const SkipInkLinkText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      const Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: ColoredBox(
          color: Color(0xFF6155F5),
          child: SizedBox(height: .8),
        ),
      ),
      Text(
        text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1,
          letterSpacing: 0,
          color: Color(0xFF6155F5),
        ),
      ),
    ],
  );
}

class OtpCodeField extends StatefulWidget {
  const OtpCodeField({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  late final TextEditingController _controller;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _focusNode.requestFocus,
    child: Stack(
      children: [
        Opacity(
          opacity: 0,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: widget.onChanged,
          ),
        ),
        Row(
          children: List.generate(11, (index) {
            if (index.isOdd) return const SizedBox(width: 10);
            final digitIndex = index ~/ 2;
            final character = digitIndex < widget.value.length
                ? widget.value[digitIndex]
                : '';
            return Expanded(
              child: SizedBox(
                height: 58,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFD8D8E0)),
                  ),
                  child: Center(
                    child: Text(
                      character,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    ),
  );
}

// =====================================================
// FIELD LABEL
// =====================================================

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text.rich(
        TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.2,
            letterSpacing: 0,
            color: Color(0xFF1A1A1A),
          ),
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(
                  color: Color(0xFFFF4444),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// PRIMARY BUTTON
// =====================================================

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(46),
          backgroundColor: const Color(0xFF6250F5),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0x996250F5),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}

// =====================================================
// AUTH DIVIDER
// =====================================================

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Divider(color: Color(0xFFE2E3E7), thickness: 1, height: 1),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30),
          child: Text(
            'hoặc',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xFF929292),
            ),
          ),
        ),
        Expanded(
          child: Divider(color: Color(0xFFE2E3E7), thickness: 1, height: 1),
        ),
      ],
    );
  }
}

// =====================================================
// GOOGLE BUTTON
// =====================================================

class GoogleButton extends StatelessWidget {
  const GoogleButton({
    super.key,
    required this.onPressed,
    this.loading = false,
  });

  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(46),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFF1A1A1A),
          side: const BorderSide(color: Color(0xFFD0D0D0), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF6155F5),
                ),
              )
            : Row(
                children: [
                  Image.asset(
                    'assets/icons/google_g.png',
                    width: 18,
                    height: 18,
                    filterQuality: FilterQuality.high,
                  ),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Tiếp tục với Google',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                          letterSpacing: 0,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                ],
              ),
      ),
    );
  }
}

// =====================================================
// FORM ERROR
// =====================================================

class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFC9C9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 17,
            color: Color(0xFF8C4D4D),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message!,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                height: 1.35,
                color: Color(0xFF654343),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
