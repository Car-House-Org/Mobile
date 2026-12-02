import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:flutter/foundation.dart';

class MockPaymentRepository {
  MockPaymentRepository._() {
    _seedDefaultCards();
  }

  static final MockPaymentRepository instance = MockPaymentRepository._();

  final List<PaymentCardModel> _cards = [];
  final ValueNotifier<int> changes = ValueNotifier<int>(0);
  int _nextId = 2;

  void _seedDefaultCards() {
    _cards
      ..clear()
      ..add(
        const PaymentCardModel(
          id: 'card_1',
          userId: 'user_1',
          cardHolderName: 'Hisham Nasser',
          last4: '4242',
          brand: CardBrand.visa,
          expiryMonth: 8,
          expiryYear: 28,
          isDefault: true,
        ),
      );
    _nextId = 2;
    changes.value++;
  }

  void resetForTesting() {
    _seedDefaultCards();
  }

  String nextCardId() => 'card_${_nextId++}';

  List<PaymentCardModel> getCardsForUser(String userId) {
    final userCards = _cards.where((c) => c.userId == userId).toList()
      ..sort((a, b) {
        if (a.isDefault == b.isDefault) {
          return 0;
        }
        return a.isDefault ? -1 : 1;
      });
    return List<PaymentCardModel>.unmodifiable(userCards);
  }

  Future<PaymentCardModel> addCard(PaymentCardModel card) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final existingForUser = _cards.where((c) => c.userId == card.userId).toList();
    final shouldBeDefault = existingForUser.isEmpty || card.isDefault;

    if (shouldBeDefault) {
      for (var i = 0; i < _cards.length; i++) {
        if (_cards[i].userId == card.userId && _cards[i].isDefault) {
          _cards[i] = _cards[i].copyWith(isDefault: false);
        }
      }
    }

    final saved = card.copyWith(
      id: card.id.isEmpty ? nextCardId() : card.id,
      isDefault: shouldBeDefault,
    );
    _cards.add(saved);
    changes.value++;
    return saved;
  }

  Future<PaymentCardModel> updateCard(PaymentCardModel updatedCard) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final index = _cards.indexWhere((c) => c.id == updatedCard.id);
    if (index == -1) {
      return addCard(updatedCard);
    }

    final userCards = _cards.where((c) => c.userId == updatedCard.userId).toList();
    var effectiveDefault = updatedCard.isDefault;

    if (userCards.length == 1) {
      effectiveDefault = true;
    }

    if (effectiveDefault) {
      for (var i = 0; i < _cards.length; i++) {
        if (_cards[i].userId == updatedCard.userId &&
            _cards[i].id != updatedCard.id &&
            _cards[i].isDefault) {
          _cards[i] = _cards[i].copyWith(isDefault: false);
        }
      }
    }

    final saved = updatedCard.copyWith(isDefault: effectiveDefault);
    _cards[index] = saved;

    final hasAnyDefault = _cards.any(
      (c) => c.userId == updatedCard.userId && c.isDefault,
    );
    if (!hasAnyDefault) {
      final firstOtherIndex = _cards.indexWhere(
        (c) => c.userId == updatedCard.userId && c.id != updatedCard.id,
      );
      if (firstOtherIndex != -1) {
        _cards[firstOtherIndex] =
            _cards[firstOtherIndex].copyWith(isDefault: true);
      } else {
        _cards[index] = saved.copyWith(isDefault: true);
      }
    }

    changes.value++;
    return _cards[index];
  }

  Future<void> deleteCard(String cardId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final index = _cards.indexWhere((c) => c.id == cardId);
    if (index == -1) {
      return;
    }

    final removed = _cards.removeAt(index);
    if (removed.isDefault) {
      final firstRemainingIndex = _cards.indexWhere(
        (c) => c.userId == removed.userId,
      );
      if (firstRemainingIndex != -1) {
        _cards[firstRemainingIndex] =
            _cards[firstRemainingIndex].copyWith(isDefault: true);
      }
    }
    changes.value++;
  }
}
