import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:equatable/equatable.dart';

enum CardBrand {
  visa,
  mastercard;

  String get label {
    switch (this) {
      case CardBrand.visa:
        return 'VISA';
      case CardBrand.mastercard:
        return 'MASTERCARD';
    }
  }

  String get logoAsset {
    switch (this) {
      case CardBrand.visa:
        return AppAssets.visaLogo;
      case CardBrand.mastercard:
        return AppAssets.mastercardLogo;
    }
  }

  static CardBrand detectFromNumber(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('4')) {
      return CardBrand.visa;
    }
    return CardBrand.mastercard;
  }
}

class PaymentCardModel extends Equatable {
  const PaymentCardModel({
    required this.id,
    required this.userId,
    required this.cardHolderName,
    required this.last4,
    required this.brand,
    required this.expiryMonth,
    required this.expiryYear,
    required this.isDefault,
  });

  final String id;
  final String userId;
  final String cardHolderName;
  final String last4;
  final CardBrand brand;
  final int expiryMonth;
  final int expiryYear;
  final bool isDefault;

  String get formattedExpiry {
    final month = expiryMonth.toString().padLeft(2, '0');
    final year = expiryYear.toString().padLeft(2, '0');
    return '$month/$year';
  }

  String get maskedNumber => '•••• •••• •••• $last4';

  PaymentCardModel copyWith({
    String? id,
    String? userId,
    String? cardHolderName,
    String? last4,
    CardBrand? brand,
    int? expiryMonth,
    int? expiryYear,
    bool? isDefault,
  }) {
    return PaymentCardModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      last4: last4 ?? this.last4,
      brand: brand ?? this.brand,
      expiryMonth: expiryMonth ?? this.expiryMonth,
      expiryYear: expiryYear ?? this.expiryYear,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        cardHolderName,
        last4,
        brand,
        expiryMonth,
        expiryYear,
        isDefault,
      ];
}
