// lib/screens/onboarding/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app_theme.dart';
import '../../widgets/glow_button.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardPage> _pages = [
    _OnboardPage(
      emoji: '🌿',
      title: 'FloraLens AI',
      subtitle: 'Your Intelligent\nPlant Companion',
      description:
          'Identify medicinal plants and detect leaf diseases instantly using advanced deep learning technology.',
      color: AppTheme.neonGreen,
    ),
    _OnboardPage(
      emoji: '🔬',
      title: 'Smart Detection',
      subtitle: 'AI-Powered\nPlant Analysis',
      description:
          'Upload any plant image and get instant identification with confidence scores, scientific names, and detailed medicinal info.',
      color: AppTheme.neonCyan,
    ),
    _OnboardPage(
      emoji: '🌱',
      title: 'Disease Guard',
      subtitle: 'Protect Your\nCrops & Plants',
      description:
          'Detect 24 types of plant diseases across multiple crops. Get treatment recommendations, prevention tips, and instant email alerts.',
      color: AppTheme.neonAmber,
    ),
    _OnboardPage(
      emoji: '🤖',
      title: 'FloraBot',
      subtitle: 'AI Chat\nAssistant',
      description:
          'Chat with our AI bot about any plant-related query. Get expert advice on herbal remedies, plant care, and disease management.',
      color: AppTheme.neonLime,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Skip
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _finishOnboarding,
                child: Text(
                  'Skip',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                ),
              ),
            ),

            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (ctx, i) => _buildPage(_pages[i]),
              ),
            ),

            // Bottom controls
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: _pages.length,
                    effect: ExpandingDotsEffect(
                      activeDotColor: page.color,
                      dotColor: AppTheme.divider,
                      dotHeight: 8,
                      dotWidth: 8,
                      expansionFactor: 3,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GlowButton(
                    label: _currentPage == _pages.length - 1
                        ? 'Get Started'
                        : 'Next',
                    onTap: _nextPage,
                    color: page.color,
                    icon: _currentPage == _pages.length - 1
                        ? Icons.rocket_launch_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(_OnboardPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Emoji in glow circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.color.withAlpha(20),
              border: Border.all(color: page.color.withAlpha(51), width: 2),
              boxShadow: [
                BoxShadow(
                  color: page.color.withAlpha(51),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Text(page.emoji, style: const TextStyle(fontSize: 64)),
            ),
          )
              .animate()
              .scale(duration: 600.ms, curve: Curves.elasticOut)
              .fadeIn(duration: 400.ms),

          const SizedBox(height: 40),

          Text(
            page.title,
            style: GoogleFonts.spaceGrotesk(
              color: page.color,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          )
              .animate()
              .slideY(begin: 0.3, duration: 500.ms)
              .fadeIn(duration: 500.ms),

          const SizedBox(height: 8),

          Text(
            page.subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          )
              .animate()
              .slideY(begin: 0.3, duration: 600.ms, delay: 100.ms)
              .fadeIn(duration: 600.ms, delay: 100.ms),

          const SizedBox(height: 20),

          Text(
            page.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 15,
              height: 1.6,
            ),
          )
              .animate()
              .fadeIn(duration: 700.ms, delay: 200.ms),
        ],
      ),
    );
  }
}

class _OnboardPage {
  final String emoji;
  final String title;
  final String subtitle;
  final String description;
  final Color color;

  const _OnboardPage({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.color,
  });
}
