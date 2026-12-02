import 'package:flutter/material.dart';

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    required this.onViewAll,
  });

  final String title;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 32,
    child: Row(
      children: [
        SizedBox(
          width: 236,
          height: 24,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
        ),
        const Spacer(),
        SizedBox(
          width: 72,
          height: 32,
          child: InkWell(
            onTap: onViewAll,
            borderRadius: BorderRadius.circular(8),
            child: const Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Xem tất cả',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        color: Color(0x991A1A1A),
                      ),
                    ),
                    SizedBox(width: 1),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: Color(0x991A1A1A),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
