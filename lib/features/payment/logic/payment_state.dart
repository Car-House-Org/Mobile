import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:equatable/equatable.dart';

enum SaveCardStatus { initial, saving, saved }

class PaymentMethodsState extends Equatable {
  const PaymentMethodsState({this.cards = const []});

  final List<PaymentCardModel> cards;

  PaymentMethodsState copyWith({List<PaymentCardModel>? cards}) {
    return PaymentMethodsState(cards: cards ?? this.cards);
  }

  @override
  List<Object?> get props => [cards];
}

class AddEditCardState extends Equatable {
  const AddEditCardState({
    this.formattedNumber = '',
    this.cardHolderName = '',
    this.expiryText = '',
    this.brand = CardBrand.visa,
    this.isDefault = true,
    this.status = SaveCardStatus.initial,
  });

  final String formattedNumber;
  final String cardHolderName;
  final String expiryText;
  final CardBrand brand;
  final bool isDefault;
  final SaveCardStatus status;

  AddEditCardState copyWith({
    String? formattedNumber,
    String? cardHolderName,
    String? expiryText,
    CardBrand? brand,
    bool? isDefault,
    SaveCardStatus? status,
  }) {
    return AddEditCardState(
      formattedNumber: formattedNumber ?? this.formattedNumber,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      expiryText: expiryText ?? this.expiryText,
      brand: brand ?? this.brand,
      isDefault: isDefault ?? this.isDefault,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        formattedNumber,
        cardHolderName,
        expiryText,
        brand,
        isDefault,
        status,
      ];
}
