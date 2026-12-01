import 'package:flutter/material.dart';

import 'skill_chip.dart';

class SkillEditorCard extends StatelessWidget {
  const SkillEditorCard({
    required this.skills,
    required this.suggestions,
    required this.inputController,
    required this.onAdd,
    required this.onRemove,
    required this.onSuggestionTap,
    super.key,
  });

  final List<String> skills;
  final List<String> suggestions;
  final TextEditingController inputController;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onSuggestionTap;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 17, 14, 18),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .30),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x1A1A1A1A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kỹ năng của bạn',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            height: 1,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 14),
        if (skills.isEmpty)
          const Text(
            'Bạn chưa thêm kỹ năng nào.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x991A1A1A),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              for (final skill in skills)
                SelectedSkillChip(
                  label: skill,
                  onRemove: () => onRemove(skill),
                ),
            ],
          ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 15),
          child: Divider(height: 1, color: Color(0x1A1A1A1A)),
        ),
        const Text(
          'Thêm kỹ năng',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            height: 1,
            fontWeight: FontWeight.w500,
            color: Color(0xCC1A1A1A),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 45,
                child: TextField(
                  controller: inputController,
                  textInputAction: TextInputAction.done,
                  maxLength: 50,
                  minLines: null,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.center,
                  onSubmitted: (_) => onAdd(),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    height: 1,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                    color: Color(0xCC1A1A1A),
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Nhập tên kỹ năng...',
                    hintStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      color: Color(0x801A1A1A),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: _inputBorder,
                    focusedBorder: _inputBorder.copyWith(
                      borderSide: const BorderSide(color: Color(0xFF6155F5)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 45,
              height: 45,
              child: IconButton(
                onPressed: onAdd,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0x336155F5),
                  foregroundColor: const Color(0xFF6155F5),
                ),
                icon: const Icon(Icons.add_rounded, size: 27),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          'Gợi ý',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            height: 1,
            fontWeight: FontWeight.w500,
            color: Color(0xCC1A1A1A),
          ),
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 7,
          runSpacing: 8,
          children: [
            for (final suggestion in suggestions)
              SuggestedSkillChip(
                label: suggestion,
                onTap:
                    skills.any(
                      (skill) =>
                          skill.toLowerCase() == suggestion.toLowerCase(),
                    )
                    ? null
                    : () => onSuggestionTap(suggestion),
              ),
          ],
        ),
      ],
    ),
  );

  static final _inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0x331A1A1A)),
  );
}
