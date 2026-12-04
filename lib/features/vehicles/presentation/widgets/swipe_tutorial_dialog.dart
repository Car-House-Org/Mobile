import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

Future<void> showSwipeTutorialDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    builder: (dialogContext) => const SwipeTutorialDialog(),
  );
}

class SwipeTutorialDialog extends StatefulWidget {
  const SwipeTutorialDialog({super.key});

  @override
  State<SwipeTutorialDialog> createState() => _SwipeTutorialDialogState();
}

class _SwipeTutorialDialogState extends State<SwipeTutorialDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slideFactor;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _slideFactor = TweenSequence<double>([
      TweenSequenceItem<double>(
        tween: ConstantTween<double>(0.0),
        weight: 300,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 400,
      ),
      TweenSequenceItem<double>(
        tween: ConstantTween<double>(1.0),
        weight: 400,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 0.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 300,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: -1.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 400,
      ),
      TweenSequenceItem<double>(
        tween: ConstantTween<double>(-1.0),
        weight: 400,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: -1.0, end: 0.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 300,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final amplitude = 68.w;

    return Dialog(
      backgroundColor: palette.bgSurface,
      surfaceTintColor: AppColors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
        side: BorderSide(color: palette.borderSubtle, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Quick Swipe Actions',
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Swipe right to delete or swipe left to edit any vehicle.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.standardGap),
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: SizedBox(
                height: 76.h,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final offset = _slideFactor.value * amplitude;
                    final isDeleteRevealed = offset >= 0;
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: Container(
                            color: AppColors.transparent,
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            alignment: isDeleteRevealed
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: Icon(
                              isDeleteRevealed
                                  ? IconsaxPlusLinear.trash
                                  : IconsaxPlusLinear.edit_2,
                              size: 24.sp,
                              color: isDeleteRevealed
                                  ? palette.accentDanger
                                  : palette.brandPrimary,
                            ),
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(offset, 0),
                          child: child,
                        ),
                      ],
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: palette.bgPrimary,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: palette.borderSubtle,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48.w,
                          height: 32.h,
                          child: Image.asset(
                            AppAssets.carWhite,
                            fit: BoxFit.contain,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hyundai Elantra',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'ABC 1234',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.largeGap),
            CustomPrimaryButton(
              text: 'Got it',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
