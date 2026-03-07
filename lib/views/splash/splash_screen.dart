import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/core/constants/app_images.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/views/splash/selection_screen.dart';
import 'package:wood_service/widgets/custom_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingItem> _onboardingItems = [
    OnboardingItem(title: AppStrings.gigaHome, image: AppImages.sofa),
    OnboardingItem(title: AppStrings.qualityFurniture, image: AppImages.sofa),
    OnboardingItem(
      title: AppStrings.exploreCuratedCollection,
      image: AppImages.sofa,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 22,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _onboardingItems.length,
                      onPageChanged: (int page) {
                        setState(() => _currentPage = page);
                      },
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: context.borderRadius(12),
                          child: Image.asset(
                            _onboardingItems[index].image,
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: context.h(16),
                    right: context.w(16),
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SelectionScreen(),
                          ),
                        );
                      },
                      child: Text(
                        AppStrings.skip,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.h(5)),
            Text(
              _onboardingItems[_currentPage].title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.h(4)),
            SizedBox(
              height: context.h(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _buildAnimatedPageIndicator(context),
              ),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.w(20),
                context.h(12),
                context.w(20),
                context.h(20),
              ),
              child: CustomButtonUtils.login(
                // backgroundColor: colorScheme.primary,
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? colorScheme.primary
                    : AppColors.brightOrange,
                color: colorScheme.onPrimary,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SelectionScreen()),
                  );
                },
                title: AppStrings.getStarted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAnimatedPageIndicator(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return List.generate(_onboardingItems.length, (i) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: context.w(25),
        height: context.h(6),
        margin: context.paddingSym(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: context.borderRadius(4),
          color: _currentPage == i
              ? Theme.of(context).brightness == Brightness.dark
                    ? colorScheme.primary
                    : AppColors.brightOrange
              : colorScheme.outline.withOpacity(0.5),
        ),
      );
    });
  }
}

class OnboardingItem {
  final String title;
  final String image;
  OnboardingItem({required this.title, required this.image});
}
