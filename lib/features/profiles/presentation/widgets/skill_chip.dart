import 'package:flutter/material.dart';

class SelectedSkillChip extends StatelessWidget {
  const SelectedSkillChip({
    required this.label,
    required this.onRemove,
    super.key,
  });

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
    height: 30,
    padding: const EdgeInsets.only(left: 12, right: 7),
    decoration: BoxDecoration(
      color: const Color(0x1A6155F5),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6155F5),
          ),
        ),
        const SizedBox(width: 5),
        InkWell(
          onTap: onRemove,
          customBorder: const CircleBorder(),
          child: const Padding(
            padding: EdgeInsets.all(2),
            child: Icon(
              Icons.close_rounded,
              size: 16,
              color: Color(0xFF6155F5),
            ),
          ),
        ),
      ],
    ),
  );
}

class SuggestedSkillChip extends StatelessWidget {
  const SuggestedSkillChip({
    required this.label,
    required this.onTap,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x331A1A1A)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add_rounded,
            size: 17,
            color: onTap == null
                ? const Color(0x4D1A1A1A)
                : const Color(0xB31A1A1A),
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1,
              fontWeight: FontWeight.w500,
              color: onTap == null
                  ? const Color(0x4D1A1A1A)
                  : const Color(0xB31A1A1A),
            ),
          ),
        ],
      ),
    ),
  );
}
