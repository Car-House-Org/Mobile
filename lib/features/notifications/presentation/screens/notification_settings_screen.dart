import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/notifications/logic/notification_cubit.dart';
import 'package:car_house_app/features/notifications/logic/notification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.notifications);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => _onBack(context),
          icon: Icon(
            IconsaxPlusLinear.arrow_left,
            size: 22.r,
            color: palette.textPrimary,
          ),
        ),
        title: const Text('Notification Settings'),
      ),
      body: SafeArea(
        child: BlocBuilder<NotificationCubit, NotificationState>(
          builder: (context, state) {
            final prefs = state.preferences;

            return ListView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontalPadding,
                vertical: AppSpacing.standardGap,
              ),
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: palette.bgSurface,
                    borderRadius: AppSpacing.cardBorderRadius,
                    border: Border.all(color: palette.borderSubtle, width: 1),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NotificationSettingSwitchRow(
                        title: 'Booking Updates',
                        subtitle:
                            'Confirmations, gate entry, receipts, and cancellations',
                        value: prefs.bookingUpdates,
                        onChanged: (value) => context
                            .read<NotificationCubit>()
                            .updatePreferences(
                              prefs.copyWith(bookingUpdates: value),
                            ),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: palette.borderSubtle,
                      ),
                      _NotificationSettingSwitchRow(
                        title: 'Arrival Reminders',
                        subtitle:
                            'Alerts when extending or nearing your arrival window',
                        value: prefs.arrivalReminders,
                        onChanged: (value) => context
                            .read<NotificationCubit>()
                            .updatePreferences(
                              prefs.copyWith(arrivalReminders: value),
                            ),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: palette.borderSubtle,
                      ),
                      _NotificationSettingSwitchRow(
                        title: 'Promotional Offers',
                        subtitle: 'Discounts and partner garage announcements',
                        value: prefs.promotionalOffers,
                        onChanged: (value) => context
                            .read<NotificationCubit>()
                            .updatePreferences(
                              prefs.copyWith(promotionalOffers: value),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NotificationSettingSwitchRow extends StatelessWidget {
  const _NotificationSettingSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
