import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/services/database_service.dart';
import '../../providers/theme_provider.dart';
import '../../shared/widgets/glass_card.dart'; // GradientButton

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final _nameController = TextEditingController();

  static const _pages = [
    _OnboardPage(
      gradient: [Color(0xFF0A0E1A), Color(0xFF141928), Color(0xFF1A2640)],
      emoji: '✨',
      title: 'Welcome to\nLuminaFlow',
      subtitle: 'Calm Clarity. Daily Flow.',
      description: 'A premium sanctuary for your tasks, habits, focus, and reflections. Beautifully designed for a calmer, more intentional life.',
    ),
    _OnboardPage(
      gradient: [Color(0xFF0D1221), Color(0xFF1A2035), Color(0xFF4ECDC420)],
      emoji: '🌊',
      title: 'Your Daily Flow',
      subtitle: 'Everything in one place',
      description: 'Manage tasks, build habits, track focus time, journal your thoughts — all in one beautifully unified experience.',
    ),
    _OnboardPage(
      gradient: [Color(0xFF0A1A0F), Color(0xFF1A2A1F), Color(0xFF6BDEA020)],
      emoji: '🌱',
      title: 'Build Lasting Habits',
      subtitle: 'Small steps, big change',
      description: 'Track your habits with a beautiful garden interface. Watch your streaks bloom as you build consistency day by day.',
    ),
    _OnboardPage(
      gradient: [Color(0xFF1A0A2E), Color(0xFF2A1A4E), Color(0xFFA78BFA20)],
      emoji: '🎯',
      title: 'Deep Focus Mode',
      subtitle: 'Enter your flow state',
      description: 'Immersive Pomodoro timer with breathing exercises to help you enter deep focus and maintain peak productivity.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    HapticFeedback.lightImpact();
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      await ref.read(themeProvider.notifier).setUserName(name);
    }
    await DatabaseService.instance.setSetting(AppConstants.keyOnboardingComplete, true);
    if (mounted) context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: _pages.length,
            itemBuilder: (_, i) => _OnboardingPage(page: _pages[i], isActive: i == _currentPage),
          ),

          // Bottom content
          SafeArea(
            child: Column(
              children: [
                const Spacer(),

                // Name input on last page
                if (isLastPage)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
                    child: Column(
                      children: [
                        Text(
                          'What should I call you?',
                          style: AppTypography.titleLarge(Colors.white.withOpacity(0.9)),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameController,
                          style: AppTypography.bodyLarge(Colors.white),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: 'Your name',
                            hintStyle: AppTypography.bodyLarge(Colors.white.withOpacity(0.4)),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: AppColors.auroraTeal, width: 1.5),
                            ),
                          ),
                          textCapitalization: TextCapitalization.words,
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
                  ),

                // Page indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _currentPage ? 24 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _currentPage
                            ? AppColors.auroraTeal
                            : Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Next/Get Started button
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                  child: Row(
                    children: [
                      if (_currentPage > 0)
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                            );
                          },
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                          ),
                        ),
                      if (_currentPage > 0) const SizedBox(width: 12),
                      Expanded(
                        child: GradientButton(
                          label: isLastPage ? 'Begin Your Flow' : 'Continue',
                          gradient: const [AppColors.auroraTeal, AppColors.deepTeal],
                          onPressed: _nextPage,
                          height: 52,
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

class _OnboardPage {
  final List<Color> gradient;
  final String emoji;
  final String title;
  final String subtitle;
  final String description;

  const _OnboardPage({
    required this.gradient,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.description,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardPage page;
  final bool isActive;

  const _OnboardingPage({required this.page, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: page.gradient,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 60, 32, 200),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(page.emoji, style: const TextStyle(fontSize: 80))
                  .animate(target: isActive ? 1 : 0)
                  .scale(
                    begin: const Offset(0.5, 0.5),
                    end: const Offset(1, 1),
                    curve: Curves.elasticOut,
                    duration: 600.ms,
                  ),
              const SizedBox(height: 32),
              Text(
                page.title,
                style: AppTypography.displayMedium(Colors.white),
                textAlign: TextAlign.center,
              ).animate(target: isActive ? 1 : 0).fadeIn(delay: 200.ms),
              const SizedBox(height: 8),
              Text(
                page.subtitle,
                style: AppTypography.bodyMedium(AppColors.auroraTeal),
                textAlign: TextAlign.center,
              ).animate(target: isActive ? 1 : 0).fadeIn(delay: 300.ms),
              const SizedBox(height: 24),
              Text(
                page.description,
                style: AppTypography.bodyMedium(Colors.white.withOpacity(0.7)).copyWith(height: 1.7),
                textAlign: TextAlign.center,
              ).animate(target: isActive ? 1 : 0).fadeIn(delay: 400.ms).slideY(begin: 0.2),
            ],
          ),
        ),
      ),
    );
  }
}
