import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/theme/theme_cubit.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/confirmation_bottom_sheet.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/auth/data/models/user_model.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:car_house_app/features/notifications/logic/notification_cubit.dart';
import 'package:car_house_app/features/notifications/logic/notification_state.dart';
import 'package:car_house_app/features/payment/data/repositories/mock_payment_repository.dart';
import 'package:car_house_app/features/profile/presentation/widgets/profile_settings_group.dart';
import 'package:car_house_app/features/profile/presentation/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showComingSoon(BuildContext context, String label) {
    AppSnackBar.showInfo(context, '$label settings coming soon');
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showConfirmationBottomSheet(
      context: context,
      title: 'Sign Out',
      subtitle: 'Are you sure you want to sign out of your CarHouse account?',
      confirmLabel: 'Sign Out',
      icon: IconsaxPlusBold.warning_2,
    );
    if (confirmed && context.mounted) {
      await context.read<SessionCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<ThemeCubit, bool>((cubit) => cubit.isDarkMode);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocBuilder<SessionCubit, SessionState>(
        builder: (context, sessionState) {
          final preferencesGroup = SettingsGroupCard(
            sectionTitle: 'Preferences',
            tiles: [
              SettingsTile(
                icon: IconsaxPlusLinear.moon,
                title: 'Dark Mode',
                onTap: () => context.read<ThemeCubit>().toggleTheme(),
                trailingWidget: SizedBox(
                  height: 28.h,
                  child: Switch(
                    value: isDark,
                    onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                  ),
                ),
              ),
              SettingsTile(
                icon: IconsaxPlusLinear.global,
                title: 'Language',
                trailingValue: 'English',
                showChevron: true,
                onTap: () => _showComingSoon(context, 'Language'),
              ),
              BlocSelector<NotificationCubit, NotificationState, int>(
                selector: (state) => state.unreadCount,
                builder: (context, unreadCount) {
                  final palette = AppColors.of(context);
                  final textTheme = Theme.of(context).textTheme;
                  return SettingsTile(
                    icon: IconsaxPlusLinear.notification,
                    title: 'Notifications',
                    showChevron: true,
                    trailingWidget: unreadCount > 0
                        ? Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: palette.accentDanger,
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                            child: Text(
                              '$unreadCount',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.onBrandPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        : null,
                    onTap: () => context.push(Routes.notifications),
                  );
                },
              ),
            ],
          );

          if (sessionState is! SessionAuthenticated) {
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                AppSpacing.standardGap,
                AppSpacing.screenHorizontalPadding,
                110.h,
              ),
              children: [
                const _GuestWelcomeCard(),
                SizedBox(height: AppSpacing.standardGap),
                preferencesGroup,
                SizedBox(height: AppSpacing.standardGap),
                SettingsGroupCard(
                  sectionTitle: 'Legal',
                  tiles: [
                    SettingsTile(
                      icon: IconsaxPlusLinear.document_text,
                      title: 'Terms & Parking Regulations',
                      showChevron: true,
                      onTap: () => context.push(Routes.terms),
                    ),
                  ],
                ),
              ],
            );
          }

          final user = sessionState.user;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontalPadding,
              AppSpacing.standardGap,
              AppSpacing.screenHorizontalPadding,
              110.h,
            ),
            children: [
              _ProfileHeaderCard(
                user: user,
                onEditTap: () => context.push(Routes.editProfile),
              ),
              SizedBox(height: AppSpacing.standardGap),
              BlocSelector<HomeCubit, HomeState, int>(
                selector: (state) => state.favoriteGarageIds.length,
                builder: (context, favoritesCount) {
                  return ValueListenableBuilder<int>(
                    valueListenable: MockPaymentRepository.instance.changes,
                    builder: (context, _, child) {
                      final cardsCount = MockPaymentRepository.instance
                          .getCardsForUser(user.id)
                          .length;
                      return SettingsGroupCard(
                        sectionTitle: 'Account',
                        tiles: [
                          SettingsTile(
                            icon: IconsaxPlusLinear.heart,
                            title: 'Favorite Garages',
                            trailingValue: '$favoritesCount',
                            showChevron: true,
                            onTap: () => context.push(Routes.favoriteGarages),
                          ),
                          SettingsTile(
                            icon: IconsaxPlusLinear.card,
                            title: 'Payment Methods',
                            trailingValue: '$cardsCount',
                            showChevron: true,
                            onTap: () => context.push(Routes.paymentMethods),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              SizedBox(height: AppSpacing.standardGap),
              preferencesGroup,
              SizedBox(height: AppSpacing.standardGap),
              SettingsGroupCard(
                sectionTitle: 'Legal & Session',
                tiles: [
                  SettingsTile(
                    icon: IconsaxPlusLinear.document_text,
                    title: 'Terms & Parking Regulations',
                    showChevron: true,
                    onTap: () => context.push(Routes.terms),
                  ),
                  SettingsTile(
                    icon: IconsaxPlusLinear.logout,
                    title: 'Sign Out',
                    isDestructive: true,
                    onTap: () => _confirmSignOut(context),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.user,
    required this.onEditTap,
  });

  final UserModel user;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      child: Row(
        children: [
          UserAvatar(
            initials: user.initials,
            avatarPath: user.avatarPath,
            size: 60.w,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge,
                ),
                SizedBox(height: 4.h),
                Text(
                  user.email,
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
          IconButton(
            onPressed: onEditTap,
            constraints: const BoxConstraints(),
            padding: EdgeInsets.all(8.r),
            icon: Icon(
              IconsaxPlusLinear.edit_2,
              size: 20.r,
              color: palette.brandPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestWelcomeCard extends StatelessWidget {
  const _GuestWelcomeCard();

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.brandPrimary.withValues(alpha: 0.12),
                ),
                child: Center(
                  child: Icon(
                    IconsaxPlusLinear.user,
                    size: 26.r,
                    color: palette.brandPrimary,
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome to CarHouse', style: textTheme.titleMedium),
                    SizedBox(height: 4.h),
                    Text(
                      'Sign in to book parking floors, manage vehicles, and access Smart Gate passes.',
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
          Row(
            children: [
              Expanded(
                child: CustomPrimaryButton(
                  text: 'Sign In',
                  onPressed: () => context.push(Routes.signIn),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: SizedBox(
                  height: 52.h,
                  child: OutlinedButton(
                    onPressed: () => context.push(Routes.signUp),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(0, 52.h),
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: const Text(
                      'Create Account',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
