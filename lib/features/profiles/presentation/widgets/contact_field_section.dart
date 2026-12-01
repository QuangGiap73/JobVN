import 'package:flutter/material.dart';

class ContactFieldSection extends StatelessWidget {
  const ContactFieldSection({
    required this.icon,
    required this.title,
    required this.controller,
    required this.onChanged,
    required this.isShared,
    required this.onSharingChanged,
    this.keyboardType,
    super.key,
  });

  final IconData icon;
  final String title;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool isShared;
  final VoidCallback onSharingChanged;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF1A1A1A)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              height: 1,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 45,
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          textAlignVertical: TextAlignVertical.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1,
            color: Color(0xB31A1A1A),
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
            suffixIcon: const Icon(
              Icons.edit_outlined,
              size: 19,
              color: Color(0xB31A1A1A),
            ),
            enabledBorder: _border,
            focusedBorder: _border.copyWith(
              borderSide: const BorderSide(color: Color(0xFF6155F5)),
            ),
          ),
        ),
      ),
      const SizedBox(height: 9),
      InkWell(
        onTap: onSharingChanged,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Row(
            children: [
              _SharingIndicator(selected: isShared),
              const SizedBox(width: 8),
              const Text(
                'Chia sẻ với nhà tuyển dụng',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  height: 1,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: Color(0xB31A1A1A),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  static final _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0x331A1A1A)),
  );
}

class _SharingIndicator extends StatelessWidget {
  const _SharingIndicator({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 15,
    height: 15,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: selected ? const Color(0xFF6155F5) : Colors.transparent,
      border: Border.all(
        color: selected ? const Color(0xFF8177FF) : const Color(0x801A1A1A),
      ),
    ),
    child: selected
        ? Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1),
            ),
          )
        : null,
  );
}
