import 'dart:async';

import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/confirmation_bottom_sheet.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/bookings/data/models/booking_model.dart';
import 'package:car_house_app/features/bookings/logic/booking_cubit.dart';
import 'package:car_house_app/features/bookings/logic/booking_state.dart';
import 'package:car_house_app/features/bookings/presentation/widgets/exit_rating_sheet.dart';
import 'package:car_house_app/features/bookings/presentation/widgets/extend_arrival_sheet.dart';
import 'package:car_house_app/features/bookings/presentation/widgets/ticket_pass_card.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/notifications/data/models/app_notification_model.dart';
import 'package:car_house_app/features/notifications/logic/notification_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class ActiveTicketScreen extends StatefulWidget {
  const ActiveTicketScreen({super.key});

  @override
  State<ActiveTicketScreen> createState() => _ActiveTicketScreenState();
}

class _ActiveTicketScreenState extends State<ActiveTicketScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();
  BookingModel? _completedSnapshot;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.bookings);
    }
  }

  String _formatCountdown(BookingModel booking) {
    final remaining = booking.arrivalDeadline.difference(_now);
    final safe = remaining.isNegative ? Duration.zero : remaining;
    final minutes = safe.inMinutes.toString().padLeft(2, '0');
    final seconds = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _formatElapsed(BookingModel booking) {
    final start = booking.enteredAt ?? booking.createdAt;
    final elapsed = _now.difference(start);
    final safe = elapsed.isNegative ? Duration.zero : elapsed;
    final hours = safe.inHours.toString().padLeft(2, '0');
    final minutes = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  int _liveEstimatedCost(BookingModel booking) {
    final start = booking.enteredAt ?? booking.createdAt;
    final elapsedMinutes = _now.difference(start).inMinutes;
    final hours = (elapsedMinutes / 60).ceil().clamp(1, 999);
    return hours * booking.pricePerHour;
  }

  Future<void> _onSimulateGateEntry() async {
    final bookingCubit = context.read<BookingCubit>();
    final sessionCubit = context.read<SessionCubit>();
    final notificationCubit = context.read<NotificationCubit>();

    final updated = await bookingCubit.simulateGateEntry();
    if (!mounted || updated == null) {
      return;
    }

    sessionCubit.updateTicketStatus(TicketStatus.active);
    notificationCubit.pushNotification(
      title: 'Gate Opened • Session Active',
      body:
          'Parking timer started on ${updated.floorName} at ${updated.garageName}.',
      category: NotificationCategory.gateEntry,
      bookingId: updated.id,
      triggerSystemBanner: true,
    );
    AppSnackBar.showSuccess(context, 'Gate opened! Parking timer started.');
  }

  Future<void> _onExtendArrivalWindow() async {
    final notificationCubit = context.read<NotificationCubit>();
    final selectedMinutes = await showExtendArrivalSheet(context);
    if (!mounted || selectedMinutes == null) {
      return;
    }
    final updated = await context
        .read<BookingCubit>()
        .extendArrivalWindow(minutes: selectedMinutes);
    if (!mounted || updated == null) {
      return;
    }
    notificationCubit.pushNotification(
      title: 'Arrival Window Extended',
      body:
          'Added +$selectedMinutes min to ticket ${updated.id} at ${updated.garageName}.',
      category: NotificationCategory.arrivalExtended,
      bookingId: updated.id,
      triggerSystemBanner: false,
    );
    AppSnackBar.showSuccess(
      context,
      'Arrival window extended by $selectedMinutes minutes',
    );
  }

  Future<void> _onCancelBooking() async {
    final bookingCubit = context.read<BookingCubit>();
    final sessionCubit = context.read<SessionCubit>();
    final homeCubit = context.read<HomeCubit>();
    final notificationCubit = context.read<NotificationCubit>();
    final router = GoRouter.of(context);

    final confirmed = await showConfirmationBottomSheet(
      context: context,
      title: 'Cancel Booking?',
      subtitle:
          'Your floor reservation will be released. Are you sure you want to cancel?',
      confirmLabel: 'Cancel Booking',
      cancelLabel: 'Keep Booking',
    );
    if (!confirmed || !mounted) {
      return;
    }

    final cancelled = await bookingCubit.cancelActiveBooking();
    if (!mounted || cancelled == null) {
      return;
    }

    sessionCubit.updateTicketStatus(TicketStatus.none);
    homeCubit.refreshGarages();
    notificationCubit.pushNotification(
      title: 'Booking Cancelled',
      body:
          'Ticket ${cancelled.id} at ${cancelled.garageName} has been cancelled.',
      category: NotificationCategory.bookingCancelled,
      bookingId: cancelled.id,
      triggerSystemBanner: false,
    );
    AppSnackBar.showInfo(context, 'Booking cancelled successfully.');
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(Routes.bookings);
    }
  }

  Future<void> _onEndParkingAndExit() async {
    final bookingCubit = context.read<BookingCubit>();
    final sessionCubit = context.read<SessionCubit>();
    final homeCubit = context.read<HomeCubit>();
    final notificationCubit = context.read<NotificationCubit>();
    final router = GoRouter.of(context);
    final reviewerName = sessionCubit.currentUser?.fullName ?? 'CarHouse User';

    final completed = await bookingCubit.completeActiveBooking();
    if (!mounted || completed == null) {
      return;
    }

    setState(() {
      _completedSnapshot = completed;
    });
    sessionCubit.updateTicketStatus(TicketStatus.none);
    homeCubit.refreshGarages();
    notificationCubit.pushNotification(
      title: 'Parking Completed',
      body:
          'Exited ${completed.garageName}. Total bill: ${completed.finalAmount} EGP.',
      category: NotificationCategory.bookingCompleted,
      bookingId: completed.id,
      triggerSystemBanner: true,
    );

    await showExitRatingSheet(
      context: context,
      completedBooking: completed,
      reviewerName: reviewerName,
      onFinished: () => router.go(Routes.bookings),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<BookingCubit, BookingState>(
      builder: (context, state) {
        final booking = state.activeBooking ?? _completedSnapshot;

        if (booking == null) {
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: IconButton(
                onPressed: _onBack,
                icon: Icon(
                  IconsaxPlusLinear.arrow_left,
                  size: 22.r,
                  color: palette.textPrimary,
                ),
              ),
              centerTitle: true,
              title: const Text('Parking Ticket'),
            ),
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.screenHorizontalPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      IconsaxPlusLinear.ticket_expired,
                      size: 48.r,
                      color: palette.textSecondary,
                    ),
                    SizedBox(height: 12.h),
                    Text('No Active Ticket', style: textTheme.titleLarge),
                    SizedBox(height: 6.h),
                    Text(
                      'Reserve a parking floor from the Home tab to get a ticket.',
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
        }

        final isConfirmed = booking.status == BookingStatus.confirmed;
        final isActive = booking.status == BookingStatus.active;
        final isError = booking.status == BookingStatus.error;

        final Color statusColor;
        final String statusLabel;
        if (isConfirmed) {
          statusColor = palette.accentWarning;
          statusLabel = 'Reserved • Waiting for Gate Entry';
        } else if (isActive) {
          statusColor = palette.accentAvailable;
          statusLabel = 'Active Session • Parked';
        } else if (isError) {
          statusColor = palette.accentDanger;
          statusLabel = 'Session Issue';
        } else {
          statusColor = palette.accentAvailable;
          statusLabel = 'Session Completed';
        }

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: IconButton(
              onPressed: _onBack,
              icon: Icon(
                IconsaxPlusLinear.arrow_left,
                size: 22.r,
                color: palette.textPrimary,
              ),
            ),
            centerTitle: true,
            title: const Text('Parking Ticket'),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                12.h,
                AppSpacing.screenHorizontalPadding,
                28.h,
              ),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(100.r),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: statusColor,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Flexible(
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelMedium?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.standardGap),
                TicketPassCard(booking: booking),
                SizedBox(height: AppSpacing.standardGap),
                if (isConfirmed || isActive)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    decoration: BoxDecoration(
                      color: palette.bgSurface,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: palette.borderSubtle, width: 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42.w,
                          height: 42.w,
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: Icon(
                              IconsaxPlusLinear.clock,
                              size: 20.r,
                              color: statusColor,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isConfirmed
                                    ? 'Arrival Window Remaining'
                                    : 'Parking Duration',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                isConfirmed
                                    ? _formatCountdown(booking)
                                    : _formatElapsed(booking),
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isActive) ...[
                          SizedBox(width: 8.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Est. Cost',
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                '${_liveEstimatedCost(booking)} EGP',
                                style: textTheme.titleMedium?.copyWith(
                                  color: palette.brandPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                if (isConfirmed) ...[
                  SizedBox(height: AppSpacing.largeGap),
                  CustomPrimaryButton(
                    text: 'Simulate Gate Entry',
                    trailingIcon: IconsaxPlusLinear.scan,
                    isLoading: state.isSubmitting,
                    onPressed: _onSimulateGateEntry,
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50.h,
                          child: OutlinedButton(
                            onPressed:
                                state.isSubmitting || booking.hasExtended
                                    ? null
                                    : _onExtendArrivalWindow,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: palette.brandPrimary,
                              disabledForegroundColor: palette.textSecondary,
                              backgroundColor: booking.hasExtended
                                  ? palette.bgSurface
                                  : palette.brandPrimary.withValues(alpha: 0.08),
                              side: BorderSide(
                                color: booking.hasExtended
                                    ? palette.borderSubtle
                                    : palette.brandPrimary,
                                width: 1,
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              minimumSize: Size(0, 50.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppSpacing.buttonBorderRadius,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  IconsaxPlusLinear.timer_1,
                                  size: 18.r,
                                  color: booking.hasExtended
                                      ? palette.textSecondary
                                      : palette.brandPrimary,
                                ),
                                SizedBox(width: 6.w),
                                Flexible(
                                  child: Text(
                                    booking.hasExtended
                                        ? 'Extended (+${booking.extendedMinutes}m)'
                                        : 'Extend Arrival',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: booking.hasExtended
                                          ? palette.textSecondary
                                          : palette.brandPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: SizedBox(
                          height: 50.h,
                          child: OutlinedButton(
                            onPressed:
                                state.isSubmitting ? null : _onCancelBooking,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: palette.accentDanger,
                              side: BorderSide(
                                color: palette.accentDanger,
                                width: 1,
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              minimumSize: Size(0, 50.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppSpacing.buttonBorderRadius,
                              ),
                            ),
                            child: Text(
                              'Cancel Booking',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium?.copyWith(
                                color: palette.accentDanger,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else if (isActive) ...[
                  SizedBox(height: AppSpacing.largeGap),
                  CustomPrimaryButton(
                    text: 'End Parking & Exit',
                    trailingIcon: IconsaxPlusLinear.logout,
                    isLoading: state.isSubmitting,
                    onPressed: _onEndParkingAndExit,
                  ),
                ],
              ],
            ),
            ),
          ),
        );
      },
    );
  }
}
