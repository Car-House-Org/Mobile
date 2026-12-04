import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/custom_text_field.dart';
import 'package:car_house_app/features/bookings/data/models/booking_model.dart';
import 'package:car_house_app/features/home/data/models/review_model.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

Future<void> showExitRatingSheet({
  required BuildContext context,
  required BookingModel completedBooking,
  required String reviewerName,
  required VoidCallback onFinished,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: AppColors.transparent,
    builder: (sheetContext) {
      return _ExitRatingSheetContent(
        completedBooking: completedBooking,
        reviewerName: reviewerName,
        onFinished: onFinished,
      );
    },
  );
}

class _ExitRatingSheetContent extends StatefulWidget {
  const _ExitRatingSheetContent({
    required this.completedBooking,
    required this.reviewerName,
    required this.onFinished,
  });

  final BookingModel completedBooking;
  final String reviewerName;
  final VoidCallback onFinished;

  @override
  State<_ExitRatingSheetContent> createState() =>
      _ExitRatingSheetContentState();
}

class _ExitRatingSheetContentState extends State<_ExitRatingSheetContent> {
  final TextEditingController _commentController = TextEditingController();
  int _selectedRating = 0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  void _onSubmit() {
    if (_selectedRating == 0) {
      AppSnackBar.showWarning(
        context,
        'Please select a star rating to submit your review, or tap Skip',
      );
      return;
    }

    final comment = _commentController.text.trim();
    final repo = MockGarageRepository.instance;
    final review = ReviewModel(
      id: repo.nextReviewId(),
      reviewerName: widget.reviewerName,
      rating: _selectedRating.toDouble(),
      comment: comment,
    );
    repo.addReviewToGarage(widget.completedBooking.garageId, review);
    context.read<HomeCubit>().refreshGarages();
    AppSnackBar.showSuccess(context, 'Thanks for your feedback!');
    Navigator.of(context).pop();
    widget.onFinished();
  }

  void _onSkip() {
    Navigator.of(context).pop();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final booking = widget.completedBooking;
    final enteredAt = booking.enteredAt ?? booking.createdAt;
    final exitedAt = booking.exitedAt ?? DateTime.now();
    final elapsed = exitedAt.difference(enteredAt);
    final durationLabel =
        '${_formatDuration(elapsed.isNegative ? Duration.zero : elapsed)} (${booking.billableHours} hr)';

    return Container(
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border(
          top: BorderSide(color: palette.borderSubtle, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontalPadding,
              14.h,
              AppSpacing.screenHorizontalPadding,
              AppSpacing.standardGap,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: palette.borderSubtle,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.standardGap),
                Row(
                  children: [
                    Container(
                      width: 44.w,
                      height: 44.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.accentAvailable.withValues(alpha: 0.14),
                      ),
                      child: Center(
                        child: Icon(
                          IconsaxPlusBold.tick_circle,
                          size: 24.r,
                          color: palette.accentAvailable,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Parking Completed',
                            style: textTheme.headlineSmall,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${booking.garageName} • ${booking.floorName}',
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
                SizedBox(height: AppSpacing.standardGap),
                Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: palette.bgPrimary,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: palette.borderSubtle, width: 1),
                  ),
                  child: Column(
                    children: [
                      _ReceiptRow(label: 'Duration', value: durationLabel),
                      SizedBox(height: 8.h),
                      _ReceiptRow(
                        label: 'Total Cost',
                        value: '${booking.totalCost} EGP',
                      ),
                      SizedBox(height: 8.h),
                      _ReceiptRow(
                        label: 'Deposit Deducted',
                        value: '-${booking.depositAmount} EGP',
                        valueColor: palette.accentAvailable,
                      ),
                      Divider(height: 18.h, color: palette.borderSubtle),
                      _ReceiptRow(
                        label: 'Remaining Paid',
                        value: '${booking.remainingDue} EGP',
                        isBold: true,
                        valueColor: palette.brandPrimary,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.standardGap),
                Text(
                  'Rate Your Experience',
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starValue = index + 1;
                    final isSelected = starValue <= _selectedRating;
                    return IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedRating = starValue;
                        });
                      },
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.star_rounded,
                        size: 34.r,
                        color: isSelected
                            ? AppColors.starRating
                            : palette.borderSubtle,
                      ),
                    );
                  }),
                ),
                SizedBox(height: 12.h),
                CustomTextField(
                  controller: _commentController,
                  hintText: 'Share your experience (optional)',
                  textInputAction: TextInputAction.done,
                ),
                SizedBox(height: AppSpacing.standardGap),
                CustomPrimaryButton(
                  text: 'Submit Review',
                  onPressed: _onSubmit,
                ),
                SizedBox(height: 8.h),
                Center(
                  child: TextButton(
                    onPressed: _onSkip,
                    child: Text(
                      'Skip',
                      style: textTheme.labelMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (isBold ? textTheme.titleSmall : textTheme.bodySmall)
                ?.copyWith(
              color: isBold ? palette.textPrimary : palette.textSecondary,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          value,
          style: (isBold ? textTheme.titleMedium : textTheme.titleSmall)
              ?.copyWith(
            color: valueColor ?? palette.textPrimary,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
