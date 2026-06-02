import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/app_storage.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int    _currentPage   = 0;
  bool   _isTamil       = false;

  static const _slides = [
    _Slide(
      icon:        Icons.calendar_today_rounded,
      titleEn:     'Manage Bookings',
      titleTa:     'பதிவுகளை நிர்வகிக்கவும்',
      subtitleEn:  'Create and track all your appointments in one place. Never miss a consultation.',
      subtitleTa:  'உங்கள் அனைத்து சந்திப்புகளையும் ஒரே இடத்தில் உருவாக்கி கண்காணிக்கவும்.',
      gradient:    [Color(0xFF1C2541), Color(0xFF2D3A6B)],
    ),
    _Slide(
      icon:        Icons.payments_rounded,
      titleEn:     'Track Payments',
      titleTa:     'கட்டணங்களை கண்காணிக்கவும்',
      subtitleEn:  'Monitor revenue, pending dues and payment history with smart analytics.',
      subtitleTa:  'வருவாய், நிலுவை தொகைகள் மற்றும் கட்டண வரலாற்றை கண்காணிக்கவும்.',
      gradient:    [Color(0xFF1C2541), Color(0xFF2D4A3B)],
    ),
    _Slide(
      icon:        Icons.bar_chart_rounded,
      titleEn:     'Grow with Analytics',
      titleTa:     'பகுப்பாய்வுடன் வளரவும்',
      subtitleEn:  'Understand your top services, customer patterns and monthly growth at a glance.',
      subtitleTa:  'உங்கள் சிறந்த சேவைகள் மற்றும் வாடிக்கையாளர் வளர்ச்சியை புரிந்துகொள்ளுங்கள்.',
      gradient:    [Color(0xFF1C2541), Color(0xFF4A2D1C)],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await AppStorage.setOnboardingSeen();
    await AppStorage.setLanguage(_isTamil ? 'ta' : 'en');
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];
    final size  = MediaQuery.sizeOf(context);

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient that animates between slides
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: slide.gradient,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Skip + Language toggle row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: _finish,
                        child: Text(
                          _isTamil ? 'தவிர்' : 'Skip',
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ),
                      // Language toggle
                      GestureDetector(
                        onTap: () => setState(() => _isTamil = !_isTamil),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.saffron.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.saffron),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.translate_rounded, size: 13, color: AppColors.saffron),
                              SizedBox(width: 5),
                              Text(
                                'Translate',
                                style: TextStyle(
                                  color: AppColors.saffron,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Page content
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemCount: _slides.length,
                    itemBuilder: (context, index) {
                      final s = _slides[index];
                      return _SlideContent(
                        slide: s,
                        isTamil: _isTamil,
                        screenSize: size,
                      );
                    },
                  ),
                ),

                // Page indicator + Next button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _slides.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width:  i == _currentPage ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? AppColors.saffron
                                  : Colors.white38,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _next,
                        child: Text(
                          _currentPage == _slides.length - 1
                              ? (_isTamil ? 'தொடங்குங்கள்' : 'Get Started')
                              : (_isTamil ? 'அடுத்து'     : 'Next'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideContent extends StatelessWidget {
  const _SlideContent({
    required this.slide,
    required this.isTamil,
    required this.screenSize,
  });

  final _Slide slide;
  final bool   isTamil;
  final Size   screenSize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon illustration
          Container(
            width: screenSize.width * 0.4,
            height: screenSize.width * 0.4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.saffron.withValues(alpha: 0.3),
                  Colors.transparent,
                ],
              ),
              border: Border.all(
                color: AppColors.saffron.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: Icon(
              slide.icon,
              size: screenSize.width * 0.18,
              color: AppColors.gold,
            ),
          )
          .animate()
          .scale(duration: 500.ms, curve: Curves.easeOutBack)
          .fade(duration: 400.ms),

          const SizedBox(height: 48),

          Text(
            isTamil ? slide.titleTa : slide.titleEn,
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSerif(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          )
          .animate()
          .slideY(begin: 0.3, duration: 400.ms, delay: 150.ms)
          .fade(duration: 400.ms, delay: 150.ms),

          const SizedBox(height: 16),

          Text(
            isTamil ? slide.subtitleTa : slide.subtitleEn,
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSans(
              fontSize: 15,
              color: Colors.white70,
              height: 1.6,
            ),
          )
          .animate()
          .slideY(begin: 0.3, duration: 400.ms, delay: 250.ms)
          .fade(duration: 400.ms, delay: 250.ms),
        ],
      ),
    );
  }
}

class _Slide {
  const _Slide({
    required this.icon,
    required this.titleEn,
    required this.titleTa,
    required this.subtitleEn,
    required this.subtitleTa,
    required this.gradient,
  });

  final IconData icon;
  final String   titleEn;
  final String   titleTa;
  final String   subtitleEn;
  final String   subtitleTa;
  final List<Color> gradient;
}
