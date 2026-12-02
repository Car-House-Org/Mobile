import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/confirmation_bottom_sheet.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/payment/logic/payment_cubit.dart';
import 'package:car_house_app/features/payment/logic/payment_state.dart';
import 'package:car_house_app/features/payment/presentation/widgets/saved_payment_card_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<SessionCubit>().currentUser?.id ?? '';

    return BlocProvider<PaymentMethodsCubit>(
      create: (_) => PaymentMethodsCubit(userId: userId),
      child: const _PaymentMethodsView(),
    );
  }
}

class _PaymentMethodsView extends StatelessWidget {
  const _PaymentMethodsView();

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.profile);
    }
  }

  Future<void> _openAddEditCard(
    BuildContext context, {
    PaymentCardModel? cardToEdit,
  }) async {
    final changed = await context.push<bool>(
      Routes.addEditCard,
      extra: cardToEdit,
    );
    if (changed == true && context.mounted) {
      context.read<PaymentMethodsCubit>().loadCards();
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PaymentCardModel card,
  ) async {
    final confirmed = await showConfirmationBottomSheet(
      context: context,
      title: 'Delete Card',
      subtitle:
          'Are you sure you want to remove ${card.brand.label} ending in ${card.last4}?',
      confirmLabel: 'Delete',
      icon: IconsaxPlusLinear.trash,
    );
    if (confirmed && context.mounted) {
      await context.read<PaymentMethodsCubit>().deleteCard(card.id);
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
        title: const Text('Payment Methods'),
      ),
      body: BlocBuilder<PaymentMethodsCubit, PaymentMethodsState>(
        builder: (context, state) {
          if (state.cards.isEmpty) {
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
                          IconsaxPlusLinear.card,
                          size: 32.r,
                          color: palette.brandPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.standardGap),
                    Text(
                      'No Saved Cards Yet',
                      style: textTheme.headlineSmall,
                    ),
                    SizedBox(height: AppSpacing.smallGap),
                    Text(
                      'Add a Visa or Mastercard for fast, seamless parking checkout.',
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

          return ListView.separated(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontalPadding,
              vertical: AppSpacing.standardGap,
            ),
            itemCount: state.cards.length,
            separatorBuilder: (context, index) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final card = state.cards[index];
              return SavedPaymentCardTile(
                card: card,
                onEdit: () => _openAddEditCard(context, cardToEdit: card),
                onDelete: () => _confirmDelete(context, card),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontalPadding,
            12.h,
            AppSpacing.screenHorizontalPadding,
            AppSpacing.standardGap,
          ),
          child: CustomPrimaryButton(
            text: 'Add New Card',
            trailingIcon: IconsaxPlusLinear.card_add,
            onPressed: () => _openAddEditCard(context),
          ),
        ),
      ),
    );
  }
}
