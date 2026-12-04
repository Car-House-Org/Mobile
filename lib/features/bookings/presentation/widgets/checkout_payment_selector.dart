import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/payment/presentation/widgets/card_brand_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class CheckoutPaymentSelector extends StatelessWidget {
  const CheckoutPaymentSelector({
    super.key,
    required this.cards,
    required this.selectedCardId,
    required this.onSelectCard,
    required this.onAddCard,
  });

  final List<PaymentCardModel> cards;
  final String? selectedCardId;
  final ValueChanged<PaymentCardModel> onSelectCard;
  final VoidCallback onAddCard;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Payment Method',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
            ),
            SizedBox(width: 8.w),
            TextButton(
              onPressed: onAddCard,
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                '+ Add Card',
                style: textTheme.labelMedium?.copyWith(
                  color: palette.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        if (cards.isEmpty)
          Material(
            color: palette.bgSurface,
            borderRadius: BorderRadius.circular(14.r),
            child: InkWell(
              onTap: onAddCard,
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 18.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: palette.borderSubtle, width: 1),
                ),
                child: Row(
                  children: [
                    Icon(
                      IconsaxPlusLinear.card_add,
                      size: 22.r,
                      color: palette.brandPrimary,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'Add a payment card to continue',
                        style: textTheme.titleSmall?.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      IconsaxPlusLinear.arrow_right_3,
                      size: 18.r,
                      color: palette.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...List.generate(cards.length, (index) {
            final card = cards[index];
            final isSelected = card.id == selectedCardId;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index < cards.length - 1 ? 10.h : 0,
              ),
              child: Material(
                color: isSelected
                    ? palette.brandPrimary.withValues(alpha: 0.08)
                    : palette.bgSurface,
                borderRadius: BorderRadius.circular(14.r),
                child: InkWell(
                  onTap: () => onSelectCard(card),
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: isSelected
                            ? palette.brandPrimary
                            : palette.borderSubtle,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 56.w,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: CardBrandLogo(
                              brand: card.brand,
                              compact: true,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '•••• ${card.last4}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Expires ${card.formattedExpiry}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          isSelected
                              ? IconsaxPlusBold.tick_circle
                              : IconsaxPlusLinear.record,
                          size: 20.r,
                          color: isSelected
                              ? palette.brandPrimary
                              : palette.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
