import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/bookings/logic/booking_cubit.dart';
import 'package:car_house_app/features/bookings/logic/booking_state.dart';
import 'package:car_house_app/features/bookings/presentation/widgets/checkout_payment_selector.dart';
import 'package:car_house_app/features/home/data/models/floor_model.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/notifications/data/models/app_notification_model.dart';
import 'package:car_house_app/features/notifications/logic/notification_cubit.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/payment/data/repositories/mock_payment_repository.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class BookingCheckoutArgs {
  const BookingCheckoutArgs({
    required this.garage,
    required this.floor,
    required this.vehicle,
  });

  final GarageModel garage;
  final FloorModel floor;
  final VehicleModel vehicle;
}

class BookingCheckoutScreen extends StatefulWidget {
  const BookingCheckoutScreen({
    super.key,
    required this.args,
  });

  final BookingCheckoutArgs args;

  @override
  State<BookingCheckoutScreen> createState() => _BookingCheckoutScreenState();
}

class _BookingCheckoutScreenState extends State<BookingCheckoutScreen> {
  List<PaymentCardModel> _cards = const [];
  String? _selectedCardId;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  void _loadCards() {
    final userId = context.read<SessionCubit>().currentUser?.id;
    if (userId == null) {
      _cards = const [];
      _selectedCardId = null;
      return;
    }
    final list = MockPaymentRepository.instance.getCardsForUser(userId);
    _cards = list;
    if (list.isEmpty) {
      _selectedCardId = null;
    } else if (_selectedCardId == null ||
        !list.any((c) => c.id == _selectedCardId)) {
      _selectedCardId = list.first.id;
    }
  }

  Future<void> _onAddCard() async {
    await context.push(Routes.addEditCard);
    if (!mounted) {
      return;
    }
    setState(_loadCards);
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  Future<void> _onConfirmAndPay(PaymentCardModel card) async {
    final user = context.read<SessionCubit>().currentUser;
    if (user == null) {
      context.push(Routes.signIn);
      return;
    }

    final bookingCubit = context.read<BookingCubit>();
    final sessionCubit = context.read<SessionCubit>();
    final homeCubit = context.read<HomeCubit>();
    final notificationCubit = context.read<NotificationCubit>();
    final router = GoRouter.of(context);

    final created = await bookingCubit.confirmBooking(
      userId: user.id,
      garage: widget.args.garage,
      floor: widget.args.floor,
      vehicle: widget.args.vehicle,
      card: card,
    );

    if (!mounted) {
      return;
    }

    if (created == null) {
      final error =
          bookingCubit.state.errorMessage ?? 'Unable to complete booking.';
      AppSnackBar.showError(context, error);
      return;
    }

    sessionCubit.updateTicketStatus(TicketStatus.confirmed);
    homeCubit.refreshGarages();
    notificationCubit.pushNotification(
      title: 'Booking Confirmed • ${created.id}',
      body:
          'Spot reserved on ${created.floorName} at ${created.garageName}. Deposit: ${created.depositAmount} EGP.',
      category: NotificationCategory.bookingConfirmed,
      bookingId: created.id,
      triggerSystemBanner: false,
    );

    AppSnackBar.showSuccess(
      context,
      'Booking confirmed! Your spot on ${widget.args.floor.name} is reserved.',
    );
    router.go(Routes.bookings);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      router.push(Routes.activeTicket);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final garage = widget.args.garage;
    final floor = widget.args.floor;
    final vehicle = widget.args.vehicle;

    PaymentCardModel? selectedCard;
    for (final card in _cards) {
      if (card.id == _selectedCardId) {
        selectedCard = card;
        break;
      }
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
        title: const Text('Booking Summary'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontalPadding,
          12.h,
          AppSpacing.screenHorizontalPadding,
          24.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: palette.bgSurface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: palette.borderSubtle, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SummaryRow(
                    icon: IconsaxPlusLinear.building_4,
                    label: 'Garage',
                    value: '${garage.name} (${garage.area})',
                  ),
                  Divider(height: 22.h, color: palette.borderSubtle),
                  _SummaryRow(
                    icon: IconsaxPlusLinear.layer,
                    label: 'Selected Floor',
                    value: floor.name,
                  ),
                  Divider(height: 22.h, color: palette.borderSubtle),
                  _SummaryRow(
                    icon: IconsaxPlusLinear.car,
                    label: 'Vehicle',
                    value: '${vehicle.model} • ${vehicle.formattedPlate}',
                  ),
                  Divider(height: 22.h, color: palette.borderSubtle),
                  _SummaryRow(
                    icon: IconsaxPlusLinear.money_2,
                    label: 'Hourly Rate',
                    value: '${garage.pricePerHour} EGP/hr',
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.standardGap),
            Container(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Reservation Deposit (1 hr)',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${garage.pricePerHour} EGP',
                        style: textTheme.titleMedium?.copyWith(
                          color: palette.brandPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: palette.brandPrimary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          IconsaxPlusLinear.info_circle,
                          size: 18.r,
                          color: palette.brandPrimary,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'This deposit secures your floor spot and will be automatically deducted from your final parking bill upon exit.',
                            style: textTheme.bodySmall?.copyWith(
                              color: palette.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.largeGap),
            CheckoutPaymentSelector(
              cards: _cards,
              selectedCardId: selectedCard?.id,
              onSelectCard: (card) {
                setState(() {
                  _selectedCardId = card.id;
                });
              },
              onAddCard: _onAddCard,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BlocSelector<BookingCubit, BookingState, bool>(
        selector: (state) => state.isSubmitting,
        builder: (context, isSubmitting) {
          return DecoratedBox(
            decoration: BoxDecoration(
              color: palette.bgSurface,
              border: Border(
                top: BorderSide(color: palette.borderSubtle, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontalPadding,
                  12.h,
                  AppSpacing.screenHorizontalPadding,
                  16.h,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pay Now',
                            style: textTheme.bodySmall?.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${garage.pricePerHour} EGP',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.headlineSmall?.copyWith(
                              color: palette.brandPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      flex: 5,
                      child: CustomPrimaryButton(
                        text: 'Confirm & Pay',
                        isLoading: isSubmitting,
                        onPressed: selectedCard != null && !isSubmitting
                            ? () => _onConfirmAndPay(selectedCard!)
                            : null,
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 18.r, color: palette.brandPrimary),
        SizedBox(width: 10.w),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
