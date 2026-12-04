import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.fullName,
    required this.area,
    required this.verified,
    this.avatarUrl,
    this.onEdit,
  });

  final String fullName;
  final String area;
  final bool verified;
  final String? avatarUrl;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          _Avatar(url: avatarUrl, name: fullName),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          height: 1,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    if (verified) ...[
                      const SizedBox(width: 6),
                      const _VerifiedBadge(size: 17),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  area,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 1,
                    letterSpacing: 0,
                    color: Color(0xB31A1A1A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        height: 40,
        child: OutlinedButton.icon(
          onPressed: onEdit,
          icon: const Icon(AppIcons.edit, size: 16),
          label: const Text('Cập nhật thông tin cơ bản'),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF6155F5),
            side: const BorderSide(color: Color(0xFF6155F5), width: 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1,
              letterSpacing: 0,
            ),
          ),
        ),
      ),
    ],
  );
}

class _VerifiedBadge extends StatelessWidget {
  const _VerifiedBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Tài khoản đã xác minh',
    image: true,
    child: CustomPaint(
      size: Size.square(size),
      painter: const _VerifiedBadgePainter(),
    ),
  );
}

class _VerifiedBadgePainter extends CustomPainter {
  const _VerifiedBadgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerRadius = size.shortestSide / 2;
    final innerRadius = outerRadius * .87;
    final badge = Path();

    for (var index = 0; index < 16; index++) {
      final angle = -math.pi / 2 + index * math.pi / 8;
      final radius = index.isEven ? outerRadius : innerRadius;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (index == 0) {
        badge.moveTo(point.dx, point.dy);
      } else {
        badge.lineTo(point.dx, point.dy);
      }
    }
    badge.close();

    final bounds = Offset.zero & size;
    canvas.drawShadow(badge, const Color(0x306155F5), 1, false);
    canvas.drawPath(
      badge,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFF6155F5),
            Color(0xFF7754F3),
            Color(0xFFFF4868),
            Color(0xFFFF6548),
          ],
          stops: [0, .34, .62, 1],
        ).createShader(bounds),
    );

    final check = Path()
      ..moveTo(size.width * .29, size.height * .52)
      ..lineTo(size.width * .44, size.height * .67)
      ..lineTo(size.width * .72, size.height * .36);
    canvas.drawPath(
      check,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .105
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _VerifiedBadgePainter oldDelegate) => false;
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name});

  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox(
      width: 68,
      height: 68,
      child: url == null
          ? _AvatarFallback(name: name)
          : Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _AvatarFallback(name: name),
            ),
    ),
  );
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFE5E0FF),
    child: Center(
      child: Text(
        name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Color(0xFF6155F5),
        ),
      ),
    ),
  );
}
