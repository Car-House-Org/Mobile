import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/custom_text_field.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/payment/data/repositories/mock_payment_repository.dart';
import 'package:car_house_app/features/payment/logic/payment_cubit.dart';
import 'package:car_house_app/features/payment/logic/payment_state.dart';
import 'package:car_house_app/features/payment/presentation/widgets/live_card_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class AddEditCardScreen extends StatelessWidget {
  const AddEditCardScreen({
    super.key,
    this.cardToEdit,
  });

  final PaymentCardModel? cardToEdit;

  @override
  Widget build(BuildContext context) {
    final userId = context.read<SessionCubit>().currentUser?.id;
    final hasExistingCards = userId != null &&
        MockPaymentRepository.instance.getCardsForUser(userId).isNotEmpty;

    return BlocProvider<AddEditCardCubit>(
      create: (_) => AddEditCardCubit(
        cardToEdit: cardToEdit,
        hasExistingCards: hasExistingCards,
      ),
      child: _AddEditCardView(cardToEdit: cardToEdit),
    );
  }
}

class _AddEditCardView extends StatefulWidget {
  const _AddEditCardView({this.cardToEdit});

  final PaymentCardModel? cardToEdit;

  @override
  State<_AddEditCardView> createState() => _AddEditCardViewState();
}

class _AddEditCardViewState extends State<_AddEditCardView> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();
  final _holderController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  bool get _isEditMode => widget.cardToEdit != null;

  bool _hasChanges(AddEditCardState state) {
    final card = widget.cardToEdit;
    if (card == null) {
      return true;
    }
    return state.cardHolderName.trim() != card.cardHolderName.trim() ||
        state.expiryText.trim() != card.formattedExpiry.trim() ||
        state.isDefault != card.isDefault;
  }

  @override
  void initState() {
    super.initState();
    final card = widget.cardToEdit;
    if (card != null) {
      _numberController.text = card.maskedNumber;
      _holderController.text = card.cardHolderName;
      _expiryController.text = card.formattedExpiry;
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    _holderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.paymentMethods);
    }
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final userId = context.read<SessionCubit>().currentUser?.id;
    if (userId == null) {
      context.go(Routes.signIn);
      return;
    }

    FocusScope.of(context).unfocus();
    context.read<AddEditCardCubit>().saveCard(
      userId: userId,
      cardNumber: _numberController.text,
      cardHolderName: _holderController.text,
      expiryText: _expiryController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return BlocListener<AddEditCardCubit, AddEditCardState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == SaveCardStatus.saved) {
          AppSnackBar.showSuccess(
            context,
            _isEditMode
                ? 'Card updated successfully'
                : 'Card saved successfully',
          );
          if (context.canPop()) {
            context.pop(true);
          } else {
            context.go(Routes.paymentMethods);
          }
        }
      },
      child: BlocBuilder<AddEditCardCubit, AddEditCardState>(
        builder: (context, state) {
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
              title: Text(_isEditMode ? 'Edit Card' : 'Add New Card'),
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                AppSpacing.standardGap,
                AppSpacing.screenHorizontalPadding,
                24.h,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                      LiveCardPreview(
                        brand: state.brand,
                        formattedNumber: state.formattedNumber,
                        cardHolderName: state.cardHolderName,
                        expiryText: state.expiryText,
                      ),
                      SizedBox(height: AppSpacing.largeGap),
                      CustomTextField(
                        label: 'Card Number',
                        hintText: '0000 0000 0000 0000',
                        prefixIcon: IconsaxPlusLinear.card,
                        suffixIcon: _isEditMode
                            ? Icon(
                                IconsaxPlusLinear.lock,
                                size: 18.r,
                                color: palette.textSecondary,
                              )
                            : null,
                        controller: _numberController,
                        readOnly: _isEditMode,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: _isEditMode
                            ? null
                            : [
                                FilteringTextInputFormatter.digitsOnly,
                                _CardNumberFormatter(),
                              ],
                        onChanged: _isEditMode
                            ? null
                            : (value) => context
                                .read<AddEditCardCubit>()
                                .updateCardNumber(value),
                        validator: _isEditMode
                            ? null
                            : AddEditCardCubit.validateCardNumber,
                      ),
                      SizedBox(height: AppSpacing.standardGap),
                      CustomTextField(
                        label: 'Cardholder Name',
                        hintText: 'Full name on card',
                        prefixIcon: IconsaxPlusLinear.user,
                        controller: _holderController,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context
                            .read<AddEditCardCubit>()
                            .updateCardHolder(value),
                        validator: AddEditCardCubit.validateCardHolder,
                      ),
                      SizedBox(height: AppSpacing.standardGap),
                      if (_isEditMode)
                        CustomTextField(
                          label: 'Expiry Date',
                          hintText: 'MM/YY',
                          prefixIcon: IconsaxPlusLinear.calendar_1,
                          controller: _expiryController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            _ExpiryDateFormatter(),
                          ],
                          onChanged: (value) => context
                              .read<AddEditCardCubit>()
                              .updateExpiry(value),
                          validator: AddEditCardCubit.validateExpiry,
                        )
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Expiry Date',
                                hintText: 'MM/YY',
                                prefixIcon: IconsaxPlusLinear.calendar_1,
                                controller: _expiryController,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  _ExpiryDateFormatter(),
                                ],
                                onChanged: (value) => context
                                    .read<AddEditCardCubit>()
                                    .updateExpiry(value),
                                validator: AddEditCardCubit.validateExpiry,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: CustomTextField(
                                label: 'CVV',
                                hintText: '•••',
                                prefixIcon: IconsaxPlusLinear.lock,
                                controller: _cvvController,
                                obscureText: true,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(4),
                                ],
                                validator: AddEditCardCubit.validateCvv,
                              ),
                            ),
                          ],
                        ),
                      SizedBox(height: AppSpacing.standardGap),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: palette.bgSurface,
                          borderRadius: AppSpacing.cardBorderRadius,
                          border: Border.all(
                            color: palette.borderSubtle,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Set as default payment method',
                                style: textTheme.titleSmall?.copyWith(
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                            Switch(
                              value: state.isDefault,
                              onChanged: state.isDefaultLocked
                                  ? null
                                  : (value) => context
                                      .read<AddEditCardCubit>()
                                      .toggleDefault(value),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            bottomNavigationBar: DecoratedBox(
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
                  child: CustomPrimaryButton(
                    text: _isEditMode ? 'Update Card' : 'Save Card',
                    isLoading: state.status == SaveCardStatus.saving,
                    onPressed: _hasChanges(state) ? _onSubmit : null,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 16) {
      digits = digits.substring(0, 16);
    }

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }

    final formatted = digits.length > 2
        ? '${digits.substring(0, 2)}/${digits.substring(2)}'
        : digits;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
