import 'package:flutter/material.dart';

import 'contact_field_section.dart';

class ContactInformationCard extends StatelessWidget {
  const ContactInformationCard({
    required this.phoneController,
    required this.zaloController,
    required this.emailController,
    required this.onPhoneChanged,
    required this.onZaloChanged,
    required this.onEmailChanged,
    required this.sharePhone,
    required this.shareZalo,
    required this.shareEmail,
    required this.onTogglePhone,
    required this.onToggleZalo,
    required this.onToggleEmail,
    super.key,
  });

  final TextEditingController phoneController;
  final TextEditingController zaloController;
  final TextEditingController emailController;
  final ValueChanged<String> onPhoneChanged;
  final ValueChanged<String> onZaloChanged;
  final ValueChanged<String> onEmailChanged;
  final bool sharePhone;
  final bool shareZalo;
  final bool shareEmail;
  final VoidCallback onTogglePhone;
  final VoidCallback onToggleZalo;
  final VoidCallback onToggleEmail;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .30),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x1A1A1A1A)),
    ),
    child: Column(
      children: [
        ContactFieldSection(
          icon: Icons.phone_outlined,
          title: 'Số điện thoại',
          controller: phoneController,
          keyboardType: TextInputType.phone,
          onChanged: onPhoneChanged,
          isShared: sharePhone,
          onSharingChanged: onTogglePhone,
        ),
        const _SectionDivider(),
        ContactFieldSection(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Zalo',
          controller: zaloController,
          keyboardType: TextInputType.phone,
          onChanged: onZaloChanged,
          isShared: shareZalo,
          onSharingChanged: onToggleZalo,
        ),
        const _SectionDivider(),
        ContactFieldSection(
          icon: Icons.mail_outline_rounded,
          title: 'Email liên hệ',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: onEmailChanged,
          isShared: shareEmail,
          onSharingChanged: onToggleEmail,
        ),
      ],
    ),
  );
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: Divider(height: 1, thickness: 1, color: Color(0x141A1A1A)),
  );
}
