import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/notifications/logic/notification_cubit.dart';
import 'package:car_house_app/features/notifications/logic/notification_state.dart';
import 'package:car_house_app/features/notifications/presentation/widgets/notification_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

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
        title: const Text('Notifications'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.horizontalSmallGap),
            child: IconButton(
              onPressed: () => context.push(Routes.notificationSettings),
              icon: Icon(
                IconsaxPlusLinear.setting_2,
                size: 22.r,
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state.notifications.isEmpty) {
            return Padding(
              padding: AppSpacing.screenPadding,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76.w,
                      height: 76.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.bgSurface,
                        border: Border.all(
                          color: palette.borderSubtle,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          IconsaxPlusLinear.notification,
                          size: 32.r,
                          color: palette.brandPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.standardGap),
                    Text(
                      'No Notifications Yet',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall,
                    ),
                    SizedBox(height: AppSpacing.smallGap),
                    Text(
                      'Updates about your parking reservations and sessions will appear here.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final unreadCount = state.unreadCount;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (unreadCount > 0)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontalPadding,
                    8.h,
                    AppSpacing.screenHorizontalPadding,
                    4.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '$unreadCount unread',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      TextButton(
                        onPressed: () =>
                            context.read<NotificationCubit>().markAllAsRead(),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Mark all as read',
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.brandPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontalPadding,
                    vertical: 12.h,
                  ),
                  itemCount: state.notifications.length,
                  separatorBuilder: (context, index) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final item = state.notifications[index];
                    return NotificationCard(
                      notification: item,
                      onTap: () =>
                          context.read<NotificationCubit>().markAsRead(item.id),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
