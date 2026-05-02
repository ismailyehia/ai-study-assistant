import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/constants.dart';
import '../../core/widgets/gradient_button.dart';
import '../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingData> _pages = [
    _OnboardingData(
      icon: Icons.auto_awesome_rounded,
      title: 'Learn Faster with AI',
      description:
          'Upload files, get summaries, and master any subject with your personal intelligent tutor.',
      badges: ['Smart Summary', 'Active Recall'],
      gradient: AppColors.primaryGradient,
    ),
    _OnboardingData(
      icon: Icons.quiz_rounded,
      title: 'AI-Powered Quizzes',
      description:
          'Test your knowledge with auto-generated quizzes. Get instant feedback and track your progress.',
      badges: ['Auto Quiz', 'Smart Scoring'],
      gradient: AppColors.primaryGradient,
    ),
    _OnboardingData(
      icon: Icons.chat_rounded,
      title: 'Chat with Your Notes',
      description:
          'Ask questions about your documents and get context-aware answers instantly from AI.',
      badges: ['Document Chat', 'AI Insight'],
      gradient: AppColors.primaryGradient,
    ),
  ];

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingComplete, true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('StudyAI',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: Text('Skip',
                      style: AppTextStyles.labelLarge.copyWith(color: AppColors.lightTextSecondary),
                    ),
                  ),
                ],
              ),
            ),

            // ── Page Content ──
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _OnboardingPage(data: _pages[index]);
                },
              ),
            ),

            // ── Get Started Button ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: GradientButton(
                text: _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                onPressed: _onNext,
              ),
            ),

            // ── Page Indicator ──
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: SmoothPageIndicator(
                controller: _pageController,
                count: _pages.length,
                effect: ExpandingDotsEffect(
                  activeDotColor: AppColors.primary,
                  dotColor: AppColors.lightBorder,
                  dotHeight: 8,
                  dotWidth: 8,
                  expansionFactor: 3,
                  spacing: 6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final String title;
  final String description;
  final List<String> badges;
  final LinearGradient gradient;

  const _OnboardingData({
    required this.icon,
    required this.title,
    required this.description,
    required this.badges,
    required this.gradient,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;
  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),

          // ── Illustration area with badges ──
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Main illustration container
              Container(
                width: double.infinity,
                height: 320,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryBg,
                      AppColors.primarySoft.withOpacity(0.3),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.purpleCardGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(data.icon, size: 56, color: Colors.white),
                  ),
                ),
              ),

              // Badge 1 (top right)
              Positioned(
                top: 16,
                right: 16,
                child: _FloatingBadge(
                  icon: Icons.auto_awesome,
                  label: data.badges[0],
                  isPrimary: true,
                ),
              ),

              // Badge 2 (bottom left)
              Positioned(
                bottom: 16,
                left: 16,
                child: _FloatingBadge(
                  icon: Icons.quiz_rounded,
                  label: data.badges[1],
                  isPrimary: false,
                ),
              ),
            ],
          ),

          const SizedBox(height: 36),

          // ── Title ──
          Text(
            data.title,
            style: AppTextStyles.displaySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.lightTextPrimary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 14),

          // ── Description ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              data.description,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.lightTextSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ── Floating badge for onboarding illustration ──
class _FloatingBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;

  const _FloatingBadge({
    required this.icon,
    required this.label,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isPrimary ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: isPrimary ? Colors.white : AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: isPrimary ? Colors.white : AppColors.lightTextPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
