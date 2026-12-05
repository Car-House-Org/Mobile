import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_text_styles.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/payment/presentation/widgets/card_brand_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LiveCardPreview extends StatelessWidget {
  const LiveCardPreview({
    super.key,
    required this.brand,
    required this.formattedNumber,
    required this.cardHolderName,
    required this.expiryText,
  });

  final CardBrand brand;
  final String formattedNumber;
  final String cardHolderName;
  final String expiryText;

  String _displayNumber() {
    if (formattedNumber.trim().isEmpty) {
      return '•••• •••• •••• ••••';
    }
    return formattedNumber;
  }

  String _displayHolder() {
    if (cardHolderName.trim().isEmpty) {
      return 'CARDHOLDER NAME';
    }
    return cardHolderName.trim().toUpperCase();
  }

  String _displayExpiry() {
    if (expiryText.trim().isEmpty) {
      return 'MM/YY';
    }
    return expiryText;
  }

  List<Color> _gradientColors() {
    switch (brand) {
      case CardBrand.visa:
        return const [AppColors.visaCardStart, AppColors.visaCardEnd];
      case CardBrand.mastercard:
        return const [
          AppColors.mastercardCardStart,
          AppColors.mastercardCardEnd,
        ];
      case CardBrand.meeza:
        return const [
          AppColors.meezaPurpleLight,
          AppColors.meezaPurpleMid,
          AppColors.meezaPurpleDark,
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _gradientColors();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      height: 196.h,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: brand == CardBrand.meeza
            ? Border.all(
                color: AppColors.meezaGold.withValues(alpha: 0.4),
                width: 1,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: (brand == CardBrand.meeza
                    ? AppColors.meezaPurpleLight
                    : colors.last)
                .withValues(alpha: 0.3),
            blurRadius: 20.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset(
                AppAssets.visaChip,
                width: 38.w,
                height: 28.h,
                fit: BoxFit.contain,
              ),
              CardBrandLogo(
                brand: brand,
                onDarkBackground: true,
              ),
            ],
          ),
          Text(
            _displayNumber(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.headlineMedium.copyWith(
              color: AppColors.onBrandPrimary,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.0,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CARDHOLDER',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.onBrandPrimary.withValues(alpha: 0.65),
                        letterSpacing: 1.0,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      _displayHolder(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.onBrandPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'EXPIRES',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onBrandPrimary.withValues(alpha: 0.65),
                      letterSpacing: 1.0,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    _displayExpiry(),
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.onBrandPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
