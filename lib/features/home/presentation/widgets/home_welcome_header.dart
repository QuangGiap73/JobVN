import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeWelcomeHeader extends StatelessWidget {
  const HomeWelcomeHeader({super.key, required this.fullName, this.avatarUrl});

  final String fullName;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: double.infinity,
        height: 62,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _HomeAvatar(url: avatarUrl, name: fullName),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 29,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Chào, ${_displayName(fullName)}!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 24,
                          height: 1,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 16,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Cơ hội việc làm phù hợp đang chờ bạn.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.montserrat(
                          fontSize: 15,
                          height: 16 / 15,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                          color: const Color(0xCC1A1A1A),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 15),
      SizedBox(
        width: 329,
        height: 34,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Sẵn sàng?',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 24,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  color: Color(0xFF6155F5),
                ),
              ),
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFFB44AEF),
                    Color(0xFFFF4848),
                    Color(0xFFFF7448),
                  ],
                  stops: [0, 0.62, 1],
                ).createShader(bounds),
                child: const Text(
                  ' Ứng tuyển nhanh',
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  static String _displayName(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'Bạn' : parts.last;
  }
}

class _HomeAvatar extends StatelessWidget {
  const _HomeAvatar({required this.url, required this.name});

  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox(
      width: 62,
      height: 62,
      child: url == null || url!.trim().isEmpty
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
  Widget build(BuildContext context) {
    final text = name.trim();
    return ColoredBox(
      color: const Color(0xFFE5E0FF),
      child: Center(
        child: Text(
          text.isEmpty ? '?' : text.characters.first.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF6155F5),
          ),
        ),
      ),
    );
  }
}
