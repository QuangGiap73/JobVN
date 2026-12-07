import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/state/auth_states.dart';
import '../providers/onboarding_provider.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  static const _slides = [
    _OnboardingSlide(
      imagePath: 'assets/images/onborading/OnBoarding_1_A.png',
      foregroundLeft: 'assets/images/onborading/OnBoarding_1_B.png',
      foregroundRight: 'assets/images/onborading/OnBoarding_1_C.png',
      title: 'Việc phù hợp. Làm\nngay khi rảnh.',
      description:
          'Khám phá công việc bán thời gian, thời\n'
          'vụ và theo ca phù hợp với lịch trình của\n'
          'bạn.',
      lightContent: true,
    ),
    _OnboardingSlide(
      imagePath: 'assets/images/onborading/OnBoarding_2.png',
      title: 'Lịch của bạn,\nviệc của bạn.',
      description:
          'Lựa chọn công việc theo ca, thời gian\nvà địa điểm phù hợp.',
    ),
    _OnboardingSlide(
      imagePath: 'assets/images/onborading/OnBoarding_3.png',
      title: 'Cơ hội mới. Bắt\nđầu ngay.',
      description: 'Kết nối đúng người, mở ra những cơ\nhội mới.',
    ),
  ];

  late final PageController _pageController;
  int _currentPage = 0;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _slides.length - 1;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (_, index) => _SlideView(
              slide: _slides[index],
              pageIndex: index,
              pageCount: _slides.length,
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, right: 20),
                child: TextButton(
                  onPressed: _finishing ? null : _finish,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Bỏ qua'),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(30, 0, 30, 20),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                widthFactor: 0.78,
                child: SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: _finishing
                        ? null
                        : isLastPage
                        ? _finish
                        : _next,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF6155F5),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF6155F5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      side: const BorderSide(color: Colors.white, width: 1.4),
                      textStyle: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: _finishing
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isLastPage ? 'Khám phá ngay' : 'Tiếp'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _next() => _pageController.nextPage(
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeInOutCubic,
  );

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await ref.read(onboardingRepositoryProvider).markIntroSeen();
    ref.invalidate(hasSeenOnboardingProvider);
    if (!mounted) return;
    final session = ref.read(sessionControllerProvider);
    context.go(
      session.status == SessionStatus.authenticated ? '/home' : '/login',
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({
    required this.slide,
    required this.pageIndex,
    required this.pageCount,
  });

  final _OnboardingSlide slide;
  final int pageIndex;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: 0,
          child: Image.asset(slide.imagePath, fit: BoxFit.cover),
        ),
        if (slide.foregroundLeft case final path?)
          Positioned(
            left: MediaQuery.sizeOf(context).width * 0.075,
            top: MediaQuery.sizeOf(context).height * 0.34,
            width: MediaQuery.sizeOf(context).width * 0.43,
            child: Transform.rotate(angle: -0.21, child: Image.asset(path)),
          ),
        if (slide.foregroundRight case final path?)
          Positioned(
            right: MediaQuery.sizeOf(context).width * 0.015,
            top: MediaQuery.sizeOf(context).height * 0.16,
            width: MediaQuery.sizeOf(context).width * 0.47,
            child: Image.asset(path),
          ),
        if (!slide.lightContent)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Color(0x12000000),
                  Color(0xE8000000),
                ],
                stops: [0.45, 0.62, 1],
              ),
            ),
          ),
        if (slide.title != null)
          SafeArea(
            top: false,
            minimum: EdgeInsets.fromLTRB(
              slide.lightContent ? 26 : 20,
              0,
              slide.lightContent ? 26 : 20,
              slide.lightContent ? 112 : 92,
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slide.title!,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 34,
                      height: 1.02,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      color: slide.lightContent
                          ? const Color(0xFF171717)
                          : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    slide.description!,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      height: 1.3,
                      fontWeight: FontWeight.w400,
                      color: slide.lightContent
                          ? const Color(0xFF343434)
                          : const Color(0xFFE7E7E7),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.center,
                    child: _PageIndicator(
                      currentPage: pageIndex,
                      pageCount: pageCount,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.currentPage, required this.pageCount});

  final int currentPage;
  final int pageCount;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(pageCount, (index) {
      final selected = index == currentPage;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        width: selected ? 18 : 6,
        height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6155F5) : const Color(0xFFB8B8B8),
          borderRadius: BorderRadius.circular(99),
        ),
      );
    }),
  );
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.imagePath,
    this.title,
    this.description,
    this.foregroundLeft,
    this.foregroundRight,
    this.lightContent = false,
  });

  final String imagePath;
  final String? title;
  final String? description;
  final String? foregroundLeft;
  final String? foregroundRight;
  final bool lightContent;
}
