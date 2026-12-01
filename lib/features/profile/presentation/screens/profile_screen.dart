import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/theme/theme_cubit.dart';
import 'package:car_house_app/core/utils/date_formatter.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/auth/data/models/user_model.dart';
import 'package:car_house_app/features/profile/presentation/widgets/profile_settings_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showComingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label settings coming soon')));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<ThemeCubit, bool>((cubit) => cubit.isDarkMode);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocBuilder<SessionCubit, SessionState>(
        builder: (context, sessionState) {
          final isAuthenticated = sessionState is SessionAuthenticated;

          final preferencesGroup = SettingsGroupCard(
            sectionTitle: 'App Preferences',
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
              SettingsTile(
                icon: IconsaxPlusLinear.notification,
                title: 'Notifications',
                showChevron: true,
                onTap: () => _showComingSoon(context, 'Notification'),
              ),
            ],
          );

          if (!isAuthenticated) {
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
          final birthDateValue = user.dateOfBirth != null
              ? DateFormatter.formatDayMonthYear(user.dateOfBirth!)
              : 'Not set';

          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontalPadding,
              AppSpacing.standardGap,
              AppSpacing.screenHorizontalPadding,
              110.h,
            ),
            children: [
              _ProfileHeaderCard(user: user),
              SizedBox(height: AppSpacing.standardGap),
              SettingsGroupCard(
                sectionTitle: 'Personal Information',
                tiles: [
                  SettingsTile(
                    icon: IconsaxPlusLinear.user,
                    title: 'Full Name',
                    trailingValue: user.fullName,
                  ),
                  SettingsTile(
                    icon: IconsaxPlusLinear.sms,
                    title: 'Email',
                    trailingValue: user.email,
                  ),
                  SettingsTile(
                    icon: IconsaxPlusLinear.call,
                    title: 'Phone Number',
                    trailingValue: user.phoneNumber ?? 'Not set',
                  ),
                  SettingsTile(
                    icon: IconsaxPlusLinear.calendar_1,
                    title: 'Date of Birth',
                    trailingValue: birthDateValue,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.standardGap),
              preferencesGroup,
              SizedBox(height: AppSpacing.standardGap),
              SettingsGroupCard(
                sectionTitle: 'Account & Legal',
                tiles: [
                  SettingsTile(
                    icon: IconsaxPlusLinear.car,
                    title: 'My Vehicles',
                    showChevron: true,
                    onTap: () => context.go(Routes.vehicles),
                  ),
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
                    onTap: () => context.read<SessionCubit>().logout(),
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
  const _ProfileHeaderCard({required this.user});

  final UserModel user;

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
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.brandPrimary.withValues(alpha: 0.14),
              border: Border.all(color: palette.brandPrimary, width: 1.5),
            ),
            child: Center(
              child: Text(
                user.initials,
                style: textTheme.headlineSmall?.copyWith(
                  color: palette.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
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
