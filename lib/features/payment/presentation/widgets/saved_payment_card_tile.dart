import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class SavedPaymentCardTile extends StatelessWidget {
  const SavedPaymentCardTile({
    super.key,
    required this.card,
    required this.onEdit,
    required this.onDelete,
  });

  final PaymentCardModel card;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(
          color: card.isDefault ? palette.brandPrimary : palette.borderSubtle,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 6.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: palette.brandPrimary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        card.brand.label,
                        style: textTheme.labelSmall?.copyWith(
                          color: palette.brandPrimary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    if (card.isDefault)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accentAvailable.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          'Default',
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.accentAvailable,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              IconButton(
                onPressed: onEdit,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.all(6.r),
                icon: Icon(
                  IconsaxPlusLinear.edit_2,
                  size: 18.r,
                  color: palette.textSecondary,
                ),
              ),
              SizedBox(width: 4.w),
              IconButton(
                onPressed: onDelete,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.all(6.r),
                icon: Icon(
                  IconsaxPlusLinear.trash,
                  size: 18.r,
                  color: palette.accentDanger,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            card.maskedNumber,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  card.cardHolderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'Exp ${card.formattedExpiry}',
                style: textTheme.labelSmall?.copyWith(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
