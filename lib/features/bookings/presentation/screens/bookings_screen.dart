import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/guest_auth_prompt.dart';
import 'package:car_house_app/features/bookings/logic/booking_cubit.dart';
import 'package:car_house_app/features/bookings/logic/booking_state.dart';
import 'package:car_house_app/features/bookings/presentation/widgets/active_booking_card.dart';
import 'package:car_house_app/features/bookings/presentation/widgets/booking_history_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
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

          return BlocBuilder<BookingCubit, BookingState>(
            builder: (context, bookingState) {
              final activeBooking = bookingState.activeBooking;
              final history = bookingState.historyBookings;

              if (activeBooking == null && history.isEmpty) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontalPadding,
                    AppSpacing.standardGap,
                    AppSpacing.screenHorizontalPadding,
                    110.h,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68.w,
                          height: 68.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.brandPrimary.withValues(alpha: 0.12),
                          ),
                          child: Center(
                            child: Icon(
                              IconsaxPlusLinear.ticket_expired,
                              size: 30.r,
                              color: palette.brandPrimary,
                            ),
                          ),
                        ),
                        SizedBox(height: AppSpacing.standardGap),
                        Text(
                          'No Bookings Yet',
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall,
                        ),
                        SizedBox(height: AppSpacing.smallGap),
                        Text(
                          'Reserve a floor spot in any nearby garage to get your smart ticket.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.largeGap),
                        SizedBox(
                          width: 210.w,
                          child: CustomPrimaryButton(
                            text: 'Explore Garages',
                            onPressed: () => context.go(Routes.home),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontalPadding,
                  8.h,
                  AppSpacing.screenHorizontalPadding,
                  110.h,
                ),
                children: [
                  if (activeBooking != null) ...[
                    Text('Active Session', style: textTheme.titleMedium),
                    SizedBox(height: 10.h),
                    ActiveBookingCard(
                      booking: activeBooking,
                      onViewTicket: () => context.push(Routes.activeTicket),
                    ),
                    SizedBox(height: AppSpacing.largeGap),
                  ],
                  Text('Booking History', style: textTheme.titleMedium),
                  SizedBox(height: 10.h),
                  if (history.isEmpty)
                    Container(
                      padding: AppSpacing.cardPadding,
                      decoration: BoxDecoration(
                        color: palette.bgSurface,
                        borderRadius: AppSpacing.cardBorderRadius,
                        border: Border.all(
                          color: palette.borderSubtle,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Your completed and cancelled bookings will appear here.',
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...List.generate(history.length, (index) {
                      final booking = history[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index < history.length - 1 ? 12.h : 0,
                        ),
                        child: BookingHistoryCard(
                          booking: booking,
                          onBookAgain: () => context.push(
                            Routes.garageDetailsPath(booking.garageId),
                          ),
                        ),
                      );
                    }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
