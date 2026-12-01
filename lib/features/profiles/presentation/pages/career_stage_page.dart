import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/career_stage_provider.dart';
import '../state/career_stage_state.dart';

class CareerStagePage extends ConsumerWidget {
  const CareerStagePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(careerStageControllerProvider);
    final notifier = ref.read(careerStageControllerProvider.notifier);
    return PopScope(
      canPop: state.currentStep == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) notifier.previous();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: const Color(0xFFF4F4F5),
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          body: LayoutBuilder(
            builder: (_, size) {
              final top = (size.maxHeight * .22).clamp(148.0, 200.0);
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/question/background_A.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  Positioned.fill(
                    top: top,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                      child: BackdropFilter(
                        // Reduced frost for a clearer glass surface.
                        // closest equivalent for the frosted-glass surface.
                        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                        child: ColoredBox(
                          // Figma Glass fill: #FFFFFF at 70% opacity.
                          color: const Color(0xB3FFFFFF),
                          child: SafeArea(
                            top: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                18,
                                10,
                                14,
                              ),
                              child: Column(
                                children: [
                                  _Progress(step: state.currentStep),
                                  const SizedBox(height: 17),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: _Question(
                                        state: state,
                                        notifier: notifier,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _NextButton(
                                    label: state.currentStep == 4
                                        ? 'Bắt đầu khám phá'
                                        : 'Tiếp tục',
                                    onTap: () {
                                      state.currentStep == 4
                                          ? context.go('/home')
                                          : notifier.next();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.state, required this.notifier});
  final CareerStageState state;
  final CareerStageController notifier;
  static const industries = [
    'Công nghệ thông tin',
    'Khoa học máy tính',
    'Thiết kế đồ họa',
    'Marketing',
    'Quản trị kinh doanh',
    'Kinh tế đối ngoại',
  ];
  static const goals = [
    'Part-time kiếm thêm thu nhập',
    'Khám phá thị trường làm việc',
    'Tìm việc lấy kinh nghiệm chuyên môn',
    'Tìm kiếm một thử thách mới',
  ];
  static const positions = [
    'Giáo viên Toán',
    'Giảng viên Toán',
    'Trợ giảng',
    'Gia sư Toán',
    'Đào tạo',
  ];
  static const locations = [
    'Hà Nội',
    'Tp.Hồ Chí Minh',
    'Đà Nẵng',
    'Huế',
    'Vinh',
    'Bắc Ninh',
    'Cần Thơ',
  ];
  @override
  Widget build(BuildContext context) => switch (state.currentStep) {
    0 => _stage(),
    1 => _SingleQuestion(
      title: 'Bạn học ngành gì?',
      hint: 'Tìm kiếm ngành học',
      options: industries
          .where(
            (e) => e.toLowerCase().contains(state.industryQuery.toLowerCase()),
          )
          .toList(),
      selected: state.selectedIndustry,
      onSearch: notifier.industryQueryChanged,
      onSelect: notifier.selectIndustry,
    ),
    2 => _SingleQuestion(
      title: 'Mục tiêu tìm việc lúc này của\nbạn?',
      options: goals,
      selected: state.selectedGoal,
      onSelect: notifier.selectGoal,
    ),
    3 => _ChipQuestion(
      title: 'Bạn quan tâm đến vị trí chuyên\nmôn nào?',
      hint: 'Tìm kiếm việc làm',
      caption: 'Vị trí gợi ý theo ngành học',
      options: positions,
      selected: state.selectedPositions,
      onSearch: notifier.positionQueryChanged,
      onTap: notifier.togglePosition,
    ),
    _ => _ChipQuestion(
      title: 'Địa điểm làm việc mong muốn\ncủa bạn?',
      hint: 'Nhập địa điểm',
      caption: 'Địa điểm phổ biến',
      options: locations,
      selected: state.selectedLocations,
      onSearch: notifier.locationQueryChanged,
      onTap: notifier.toggleLocation,
    ),
  };
  Widget _stage() {
    final data = [
      (
        CareerStage.student,
        'Sinh viên',
        'Đang học ĐH, CĐ, Trung cấp',
        'assets/images/question/anh_A.png',
      ),
      (
        CareerStage.graduated,
        'Đã tốt nghiệp',
        'Tốt nghiệp các trường ĐH, CĐ, Trung cấp và chưa đi làm',
        'assets/images/question/anh_B.png',
      ),
      (
        CareerStage.experienced,
        'Đã đi làm',
        'Đã hoặc sắp đi làm',
        'assets/images/question/anh_C.png',
      ),
    ];
    return Column(
      children: [
        const _Title('Bạn đang ở giai đoạn nào của sự\nnghiệp?'),
        const SizedBox(height: 25),
        ...data.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Center(
              child: SizedBox(
                width: 376,
                child: _StageCard(
                  title: e.$2,
                  subtitle: e.$3,
                  asset: e.$4,
                  selected: state.selectedStage == e.$1,
                  onTap: () => notifier.select(e.$1),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SingleQuestion extends StatelessWidget {
  const _SingleQuestion({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.hint,
    this.onSearch,
  });
  final String title;
  final List<String> options;
  final String? selected, hint;
  final ValueChanged<String> onSelect;
  final ValueChanged<String>? onSearch;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Title(title),
      if (hint != null) ...[
        const SizedBox(height: 17),
        _Search(hint!, onSearch!),
      ],
      const SizedBox(height: 14),
      ...options.map(
        (e) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Center(
            child: SizedBox(
              width: 364,
              child: _Choice(
                label: e,
                selected: selected == e,
                onTap: () => onSelect(e),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _ChipQuestion extends StatelessWidget {
  const _ChipQuestion({
    required this.title,
    required this.hint,
    required this.caption,
    required this.options,
    required this.selected,
    required this.onSearch,
    required this.onTap,
  });
  final String title, hint, caption;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onSearch, onTap;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Center(child: _Title(title)),
      const SizedBox(height: 17),
      _Search(hint, onSearch),
      const SizedBox(height: 15),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          caption,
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
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((e) {
            final active = selected.contains(e);
            return _OptionChip(
              label: e,
              selected: active,
              onTap: () => onTap(e),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? const Color(0xFFE5E0FF) : Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: selected
              ? Border.all(color: const Color(0xFF6155F5), width: 1)
              : null,
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1,
              letterSpacing: 0,
              color: selected
                  ? const Color(0xFF6155F5)
                  : const Color(0xB31A1A1A),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 58,
    child: Center(
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => const LinearGradient(
          colors: [
            Color(0xFF6248FF),
            Color(0xFF6248FF),
            Color(0xFFFF4848),
            Color(0xFFFF7448),
          ],
          stops: [0, .24, .76, 1],
        ).createShader(bounds),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 24,
            fontWeight: FontWeight.w600,
            height: 1,
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
      ),
    ),
  );
}

class _Search extends StatelessWidget {
  const _Search(this.hint, this.changed);
  final String hint;
  final ValueChanged<String> changed;
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 376,
      height: 50,
      child: TextField(
        onChanged: changed,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1,
          letterSpacing: 0,
        ),
        decoration: InputDecoration(
          constraints: const BoxConstraints.tightFor(height: 50),
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1,
            letterSpacing: 0,
            color: Color(0x801A1A1A),
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 12, right: 8),
            child: Icon(
              Icons.search_rounded,
              size: 20,
              color: Color(0x801A1A1A),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 40,
            maxWidth: 40,
            minHeight: 50,
            maxHeight: 50,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: selected ? Colors.white : Colors.white.withValues(alpha: .38),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Container(
        height: 44,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF6155F5) : const Color(0x801A1A1A),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ),
            _Dot(selected, size: 20, fillRatio: .7),
          ],
        ),
      ),
    ),
  );
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.selected,
    required this.onTap,
  });
  final String title, subtitle, asset;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: selected
        ? const Color(0xFFF0EDFF)
        : Colors.white.withValues(alpha: .38),
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 91,
        padding: const EdgeInsets.fromLTRB(8, 0, 9, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF6155F5) : const Color(0xCC1A1A1A),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 88,
              height: 91,
              child: Transform.translate(
                offset: const Offset(5, 1),
                child: Transform.scale(
                  scale: 1.12,
                  alignment: Alignment.bottomCenter,
                  child: Image.asset(
                    asset,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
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
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1,
                      letterSpacing: 0,
                      color: Color(0x991A1A1A),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            _Dot(selected, size: 20, fillRatio: .7),
          ],
        ),
      ),
    ),
  );
}

class _Dot extends StatelessWidget {
  const _Dot(this.selected, {this.size = 15, this.fillRatio = .5});
  final bool selected;
  final double size;
  final double fillRatio;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? const Color(0xFF6155F5) : const Color(0xFF66666D),
      ),
    ),
    alignment: Alignment.center,
    child: selected
        ? DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF6155F5),
            ),
            child: SizedBox(width: size * fillRatio, height: size * fillRatio),
          )
        : null,
  );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.step});
  final int step;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 205,
    height: 7,
    child: Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x1A1A1A1A),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 205 * (step + 1) / 5,
          decoration: BoxDecoration(
            color: const Color(0xFF6155F5),
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ],
    ),
  );
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 342),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            backgroundColor: const Color(0xFF6155F5),
            foregroundColor: const Color(0xE6FFFFFF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 0,
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1,
              letterSpacing: 0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded, size: 19),
            ],
          ),
        ),
      ),
    ),
  );
}
