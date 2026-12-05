import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/payment/data/repositories/mock_payment_repository.dart';
import 'package:car_house_app/features/payment/logic/payment_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentMethodsCubit extends Cubit<PaymentMethodsState> {
  PaymentMethodsCubit({
    required this.userId,
    MockPaymentRepository? repository,
  })  : _repository = repository ?? MockPaymentRepository.instance,
        super(const PaymentMethodsState()) {
    _listener = loadCards;
    _repository.changes.addListener(_listener);
    loadCards();
  }

  final String userId;
  final MockPaymentRepository _repository;
  late final VoidCallback _listener;

  void loadCards() {
    if (isClosed) {
      return;
    }
    emit(state.copyWith(cards: _repository.getCardsForUser(userId)));
  }

  Future<void> deleteCard(String cardId) async {
    await _repository.deleteCard(cardId);
  }

  @override
  Future<void> close() {
    _repository.changes.removeListener(_listener);
    return super.close();
  }
}

class AddEditCardCubit extends Cubit<AddEditCardState> {
  AddEditCardCubit({
    PaymentCardModel? cardToEdit,
    bool hasExistingCards = false,
    MockPaymentRepository? repository,
  })  : _cardToEdit = cardToEdit,
        _repository = repository ?? MockPaymentRepository.instance,
        super(
          cardToEdit != null
              ? AddEditCardState(
                  formattedNumber: cardToEdit.maskedNumber,
                  cardHolderName: cardToEdit.cardHolderName,
                  expiryText: cardToEdit.formattedExpiry,
                  brand: cardToEdit.brand,
                  isDefault: cardToEdit.isDefault,
                  isDefaultLocked: false,
                )
              : AddEditCardState(
                  isDefault: !hasExistingCards,
                  isDefaultLocked: !hasExistingCards,
                ),
        );

  final PaymentCardModel? _cardToEdit;
  final MockPaymentRepository _repository;

  bool get isEditMode => _cardToEdit != null;

  void updateCardNumber(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    final brand = digits.isEmpty
        ? CardBrand.visa
        : CardBrand.detectFromNumber(digits);
    emit(state.copyWith(formattedNumber: value, brand: brand));
  }

  void updateCardHolder(String value) {
    emit(state.copyWith(cardHolderName: value));
  }

  void updateExpiry(String value) {
    emit(state.copyWith(expiryText: value));
  }

  void toggleDefault(bool value) {
    if (state.isDefaultLocked) {
      return;
    }
    emit(state.copyWith(isDefault: value));
  }

  static String? validateCardNumber(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return 'Card number is required';
    }
    if (digits.length != 16) {
      return 'Card number must be 16 digits';
    }
    return null;
  }

  static String? validateCardHolder(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Cardholder name is required';
    }
    if (value.trim().length < 2) {
      return 'Enter a valid cardholder name';
    }
    return null;
  }

  static String? validateExpiry(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Expiry date is required';
    }
    final parts = text.split('/');
    if (parts.length != 2 || parts[0].length != 2 || parts[1].length != 2) {
      return 'Use MM/YY format';
    }
    final month = int.tryParse(parts[0]);
    final year = int.tryParse(parts[1]);
    if (month == null || year == null || month < 1 || month > 12) {
      return 'Invalid expiry month';
    }
    final now = DateTime.now();
    final fullYear = 2000 + year;
    final lastMomentOfExpiryMonth = DateTime(fullYear, month + 1, 0, 23, 59);
    if (lastMomentOfExpiryMonth.isBefore(now)) {
      return 'Card has expired';
    }
    return null;
  }

  static String? validateCvv(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return 'CVV is required';
    }
    if (digits.length < 3 || digits.length > 4) {
      return '3 or 4 digits';
    }
    return null;
  }

  Future<void> saveCard({
    required String userId,
    required String cardNumber,
    required String cardHolderName,
    required String expiryText,
  }) async {
    emit(state.copyWith(status: SaveCardStatus.saving));

    final parts = expiryText.trim().split('/');
    final month = int.parse(parts[0]);
    final year = int.parse(parts[1]);

    if (_cardToEdit != null) {
      final updated = _cardToEdit.copyWith(
        cardHolderName: cardHolderName.trim(),
        expiryMonth: month,
        expiryYear: year,
        isDefault: state.isDefault,
      );
      await _repository.updateCard(updated);
    } else {
      final digits = cardNumber.replaceAll(RegExp(r'[^0-9]'), '');
      final last4 = digits.substring(digits.length - 4);
      final brand = CardBrand.detectFromNumber(digits);
      final newCard = PaymentCardModel(
        id: _repository.nextCardId(),
        userId: userId,
        cardHolderName: cardHolderName.trim(),
        last4: last4,
        brand: brand,
        expiryMonth: month,
        expiryYear: year,
        isDefault: state.isDefault,
      );
      await _repository.addCard(newCard);
    }

    if (isClosed) {
      return;
    }
    emit(state.copyWith(status: SaveCardStatus.saved));
  }
}
