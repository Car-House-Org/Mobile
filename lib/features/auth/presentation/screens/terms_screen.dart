import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const List<_TermsSectionData> _sections = [
    _TermsSectionData(
      title: '1. Acceptance of Terms',
      body:
          'By creating a CarHouse account or reserving parking through our platform, you agree to comply with these Terms of Service and all facility parking regulations.',
    ),
    _TermsSectionData(
      title: '2. Floor-Based Reservations',
      body:
          'All CarHouse bookings grant access to a selected parking floor rather than a specific numbered spot. Drivers may park in any unmarked available space on their reserved floor.',
    ),
    _TermsSectionData(
      title: '3. Smart Gate & QR Access',
      body:
          'Entry and exit are managed via license plate recognition and your digital QR parking pass. Please ensure the vehicle plate registered on your account matches the vehicle entering the garage.',
    ),
    _TermsSectionData(
      title: '4. Payments, Overstays & Cancellations',
      body:
          'Parking fees are settled securely via Card, Wallet, or InstaPay. Staying beyond your reserved duration incurs standard hourly overstay charges automatically billed to your account.',
    ),
    _TermsSectionData(
      title: '5. Facility Safety & Conduct',
      body:
          'Drivers must follow posted speed limits, directional signs, and staff instructions at all times. CarHouse is not responsible for personal belongings left inside parked vehicles.',
    ),
    _TermsSectionData(
      title: '6. Privacy & Account Security',
      body:
          'Your personal details, vehicle plates, and payment preferences are encrypted and used solely to deliver smart parking access, receipts, and customer support.',
    ),
  ];

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.signUp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => _onBack(context),
          icon: Icon(
            IconsaxPlusLinear.arrow_left,
            size: 22.r,
            color: palette.textPrimary,
          ),
        ),
        title: const Text('Terms & Regulations'),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontalPadding,
            vertical: AppSpacing.standardGap,
          ),
          itemCount: _sections.length + 1,
          separatorBuilder: (context, index) =>
              SizedBox(height: AppSpacing.standardGap),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CarHouse Terms of Service & Parking Regulations',
                    style: textTheme.headlineMedium,
                  ),
                  SizedBox(height: AppSpacing.smallGap),
                  Text(
                    'Last updated: December 2026',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              );
            }

            final section = _sections[index - 1];
            return _TermsSectionCard(section: section);
          },
        ),
      ),
    );
  }
}

class _TermsSectionData {
  const _TermsSectionData({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;
}

class _TermsSectionCard extends StatelessWidget {
  const _TermsSectionCard({required this.section});

  final _TermsSectionData section;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: textTheme.titleMedium?.copyWith(color: palette.textPrimary),
          ),
          SizedBox(height: AppSpacing.smallGap),
          Text(
            section.body,
            style: textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}
