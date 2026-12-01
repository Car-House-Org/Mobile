import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/theme/app_text_styles.dart';
import 'package:car_house_app/features/onboarding/data/onboarding_page_model.dart';
import 'package:car_house_app/features/onboarding/logic/onboarding_cubit.dart';
import 'package:car_house_app/features/onboarding/logic/onboarding_state.dart';
import 'package:car_house_app/features/onboarding/presentation/widgets/onboarding_page_item.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (_) => OnboardingCubit(),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  late final PageController _pageController;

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

  Future<void> _finishOnboarding() async {
    await context.read<OnboardingCubit>().completeOnboarding();
    if (!mounted) {
      return;
    }
    context.go(Routes.home);
  }

  void _goToNextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToPreviousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onLanguagePressed() {}

  @override
  Widget build(BuildContext context) {
    const pages = OnboardingPageModel.items;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                AppSpacing.standardGap,
                AppSpacing.screenHorizontalPadding,
                0,
              ),
              child: _OnboardingTopBar(
                onLanguageTap: _onLanguagePressed,
                onSkipTap: _finishOnboarding,
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) =>
                    context.read<OnboardingCubit>().onPageChanged(index),
                itemBuilder: (context, index) {
                  final item = pages[index];
                  return OnboardingPageItem(
                    imagePath: item.imagePath,
                    title: item.title,
                    subtitle: item.subtitle,
                  );
                },
              ),
            ),
            BlocBuilder<OnboardingCubit, OnboardingState>(
              builder: (context, state) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontalPadding,
                    AppSpacing.standardGap,
                    AppSpacing.screenHorizontalPadding,
                    AppSpacing.largeGap,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _OnboardingPageIndicator(
                        pageCount: pages.length,
                        currentPage: state.currentPage,
                      ),
                      SizedBox(height: AppSpacing.extraLargeGap),
                      _OnboardingBottomControls(
                        currentPage: state.currentPage,
                        totalPages: pages.length,
                        onBack: _goToPreviousPage,
                        onNext: _goToNextPage,
                        onGetStarted: _finishOnboarding,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar({
    required this.onLanguageTap,
    required this.onSkipTap,
  });

  final VoidCallback onLanguageTap;
  final VoidCallback onSkipTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Material(
          color: palette.bgSurface,
          borderRadius: BorderRadius.circular(4.r),
          child: InkWell(
            onTap: onLanguageTap,
            borderRadius: BorderRadius.circular(4.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4.r),
                border: Border.all(color: palette.borderSubtle, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    IconsaxPlusLinear.global,
                    size: 16.r,
                    color: palette.textPrimary,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'العربية',
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.textPrimary,
                      fontFamily: AppTextStyles.arabicFontFamily,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: onSkipTap,
          style: TextButton.styleFrom(
            foregroundColor: palette.textSecondary,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Skip',
            style: textTheme.labelMedium?.copyWith(
              color: palette.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _OnboardingPageIndicator extends StatelessWidget {
  const _OnboardingPageIndicator({
    required this.pageCount,
    required this.currentPage,
  });

  final int pageCount;
  final int currentPage;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pageCount, (index) {
        final isActive = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: isActive ? 24.w : 6.w,
          height: 6.h,
          decoration: BoxDecoration(
            color: isActive
                ? palette.brandPrimary
                : palette.textSecondary.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(3.r),
          ),
        );
      }),
    );
  }
}

class _OnboardingBottomControls extends StatelessWidget {
  const _OnboardingBottomControls({
    required this.currentPage,
    required this.totalPages,
    required this.onBack,
    required this.onNext,
    required this.onGetStarted,
  });

  final int currentPage;
  final int totalPages;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final isFirstPage = currentPage == 0;
    final isLastPage = currentPage == totalPages - 1;

    if (isFirstPage) {
      return _OnboardingPrimaryButton(
        label: 'Next',
        onPressed: onNext,
      );
    }

    return Row(
      children: [
        _OnboardingBackButton(onPressed: onBack),
        SizedBox(width: 12.w),
        Expanded(
          child: _OnboardingPrimaryButton(
            label: isLastPage ? 'Get Started' : 'Next',
            onPressed: isLastPage ? onGetStarted : onNext,
          ),
        ),
      ],
    );
  }
}

class _OnboardingBackButton extends StatelessWidget {
  const _OnboardingBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    return SizedBox(
      width: 52.w,
      height: 52.h,
      child: Material(
        color: palette.bgSurface,
        borderRadius: AppSpacing.buttonBorderRadius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppSpacing.buttonBorderRadius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppSpacing.buttonBorderRadius,
              border: Border.all(color: palette.borderSubtle, width: 1),
            ),
            child: Center(
              child: Icon(
                IconsaxPlusLinear.arrow_left,
                size: 20.r,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPrimaryButton extends StatelessWidget {
  const _OnboardingPrimaryButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppSpacing.buttonBorderRadius,
        boxShadow: [
          BoxShadow(
            color: palette.brandPrimary.withValues(alpha: 0.3),
            blurRadius: 16.r,
            spreadRadius: 0,
          ),
        ],
      ),
      child: SizedBox(
        height: 52.h,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(0, 52.h),
            shape: RoundedRectangleBorder(
              borderRadius: AppSpacing.buttonBorderRadius,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label),
              SizedBox(width: 8.w),
              Icon(
                IconsaxPlusLinear.arrow_right,
                size: 20.r,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
