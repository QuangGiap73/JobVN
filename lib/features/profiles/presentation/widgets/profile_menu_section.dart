import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';

class ProfileMenuItemData {
  const ProfileMenuItemData({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class ProfileMenuSection extends StatelessWidget {
  const ProfileMenuSection({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<ProfileMenuItemData> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          height: 24 / 18,
          letterSpacing: 0,
          color: Color(0xFF1A1A1A),
        ),
      ),
      const SizedBox(height: 10),
      DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .30),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x1A1A1A1A), width: 1),
        ),
        child: Column(
          children: [
            for (var index = 0; index < items.length; index++)
              _ProfileMenuTile(
                item: items[index],
                showDivider: index != items.length - 1,
              ),
          ],
        ),
      ),
    ],
  );
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({required this.item, required this.showDivider});

  final ProfileMenuItemData item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: item.onTap,
    borderRadius: BorderRadius.circular(12),
    child: SizedBox(
      height: 56,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: Row(
                children: [
                  Icon(item.icon, size: 20, color: const Color(0xFF29292E)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1,
                        letterSpacing: 0,
                        color: Color(0xCC1A1A1A),
                      ),
                    ),
                  ),
                  const Icon(
                    AppIcons.arrowRight,
                    size: 24,
                    color: Color(0xCC1A1A1A),
                  ),
                ],
              ),
            ),
          ),
          if (showDivider)
            const Positioned(
              left: 14,
              right: 14,
              bottom: 0,
              child: Divider(height: 1, color: Color(0x141A1A1A)),
            ),
        ],
      ),
    ),
  );
}
