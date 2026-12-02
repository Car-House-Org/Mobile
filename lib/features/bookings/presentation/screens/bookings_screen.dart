import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/guest_auth_prompt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      body: BlocBuilder<SessionCubit, SessionState>(
        builder: (context, sessionState) {
          if (sessionState is! SessionAuthenticated) {
            return const GuestAuthPrompt(
              icon: IconsaxPlusLinear.calendar_tick,
              title: 'Sign In to View Bookings',
              subtitle:
                  'Create an account or sign in to reserve parking spots and manage your active tickets.',
            );
          }

          final status = sessionState.user.ticketStatus;
          final Color accentColor;
          final String title;
          final String subtitle;
          final IconData icon;

          switch (status) {
            case TicketStatus.active:
              accentColor = palette.accentAvailable;
              title = 'Active Parking Session';
              subtitle =
                  'You are currently parked at El Shorouk Garage with an active timer.';
              icon = IconsaxPlusBold.ticket;
            case TicketStatus.confirmed:
              accentColor = palette.accentWarning;
              title = 'Upcoming Confirmed Booking';
              subtitle =
                  'Your floor reservation is confirmed. Drive in anytime to start your session.';
              icon = IconsaxPlusBold.ticket;
            case TicketStatus.error:
              accentColor = palette.accentDanger;
              title = 'Ticket Action Required';
              subtitle =
                  'There was an issue with your current parking session. Please contact garage support.';
              icon = IconsaxPlusBold.warning_2;
            case TicketStatus.none:
              accentColor = palette.brandPrimary;
              title = 'No Active Bookings Yet';
              subtitle =
                  'Select any nearby garage on the Home tab to reserve a parking floor.';
              icon = IconsaxPlusLinear.calendar_tick;
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontalPadding,
              AppSpacing.standardGap,
              AppSpacing.screenHorizontalPadding,
              110.h,
            ),
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontalPadding,
                  vertical: AppSpacing.extraLargeGap,
                ),
                decoration: BoxDecoration(
                  color: palette.bgSurface,
                  borderRadius: AppSpacing.cardBorderRadius,
                  border: Border.all(color: palette.borderSubtle, width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64.w,
                      height: 64.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor.withValues(alpha: 0.14),
                      ),
                      child: Center(
                        child: Icon(
                          icon,
                          size: 30.r,
                          color: accentColor,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.standardGap),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall,
                    ),
                    SizedBox(height: AppSpacing.smallGap),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
