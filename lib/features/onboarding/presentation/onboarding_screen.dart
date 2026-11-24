import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';

class _Page {
  const _Page(this.icon, this.title, this.body, this.sideIcons);

  final IconData icon;
  final String title;
  final String body;
  final List<IconData> sideIcons;
}

/// Three intro pages (Figma Common 2): illustration card, title, text,
/// page dots, "Skip" and "Next".
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _Page(
      Icons.location_on_outlined,
      AppStrings.onboarding1Title,
      AppStrings.onboarding1Body,
      [
        Icons.home_repair_service_outlined,
        Icons.map_outlined,
        Icons.star_outline,
      ],
    ),
    _Page(
      Icons.search,
      AppStrings.onboarding2Title,
      AppStrings.onboarding2Body,
      [Icons.handyman_outlined, Icons.water_drop_outlined, Icons.bolt_outlined],
    ),
    _Page(
      Icons.wifi_off_rounded,
      AppStrings.onboarding3Title,
      AppStrings.onboarding3Body,
      [Icons.save_outlined, Icons.sync, Icons.check_circle_outline],
    ),
  ];

  // PageController moves between pages and tells us the current one.
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _pages.length - 1) {
      widget.onDone();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: widget.onDone,
                child: Text(AppStrings.skip, style: AppTextStyles.body),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _PageView(page: _pages[i]),
              ),
            ),
            // Page dots: the current one is a longer teal bar.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _index ? 28 : 12,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? AppColors.primary
                          : AppColors.divider,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(
                label: isLast ? AppStrings.start : AppStrings.next,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageView extends StatelessWidget {
  const _PageView({required this.page});

  final _Page page;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      children: [
        const SizedBox(height: AppSpacing.lg),
        // Illustration card: big teal circle with small icons around it.
        AspectRatio(
          aspectRatio: 1.2,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 170,
                  height: 170,
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(page.icon, color: AppColors.onPrimary, size: 48),
                ),
                Positioned(
                  top: 30,
                  right: 40,
                  child: _Bubble(page.sideIcons[0]),
                ),
                Positioned(
                  top: 40,
                  left: 36,
                  child: _Bubble(page.sideIcons[1]),
                ),
                Positioned(
                  bottom: 30,
                  right: 80,
                  child: _Bubble(page.sideIcons[2]),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(page.title, style: AppTextStyles.display),
        const SizedBox(height: AppSpacing.sm),
        Text(page.body, style: AppTextStyles.secondary.copyWith(fontSize: 15)),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.primary, size: 24),
    );
  }
}
