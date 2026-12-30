import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/meal_connect_logo.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final AppStore store;

  const OnboardingScreen({super.key, required this.store});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingItem> _pages = [
    _OnboardingItem(
      title: 'Register for meals',
      description:
          'Easily collect meal registrations from community members so every kitchen knows who is coming to dine.',
      icon: Icons.how_to_reg_rounded,
      accentColor: AppColors.primaryGreen,
      tintColor: AppColors.softGreen,
      badge: 'Step 1 of 3',
    ),
    _OnboardingItem(
      title: 'Plan food quantities',
      description:
          'Turn registrations into clear meal plans and ingredient quantities before cooking begins.',
      icon: Icons.soup_kitchen_rounded,
      accentColor: AppColors.accentOrange,
      tintColor: AppColors.softOrange,
      badge: 'Step 2 of 3',
    ),
    _OnboardingItem(
      title: 'Reduce food wastage',
      description:
          'Track attendance alongside preparation to cook the right portions and minimize leftover food.',
      icon: Icons.eco_rounded,
      accentColor: AppColors.primaryGreen,
      tintColor: AppColors.softGreen,
      badge: 'Step 3 of 3',
    ),
  ];

  void _goToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => HomeScreen(store: widget.store),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _goToHome();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  const MealConnectLogo(size: 34),
                  const SizedBox(width: 10),
                  Text('MealConnect', style: textTheme.titleMedium),
                  const Spacer(),
                  TextButton(
                    onPressed: _goToHome,
                    child: Text(
                      'Skip',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    return Center(
                      child: SoftCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 34,
                        ),
                        borderRadius: 28,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: item.tintColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item.badge,
                                style: textTheme.labelMedium?.copyWith(
                                  color: item.accentColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Container(
                              width: 126,
                              height: 126,
                              decoration: BoxDecoration(
                                color: item.tintColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item.icon,
                                size: 60,
                                color: item.accentColor,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Text(
                              item.title,
                              style: textTheme.headlineMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              item.description,
                              style: textTheme.bodyLarge?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primaryGreen
                          : AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: isLastPage
                    ? FilledButton.icon(
                        onPressed: _goToHome,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Get Started'),
                      )
                    : ElevatedButton(
                        onPressed: _onNext,
                        child: const Text('Next'),
                      ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingItem {
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final Color tintColor;
  final String badge;

  const _OnboardingItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.tintColor,
    required this.badge,
  });
}
