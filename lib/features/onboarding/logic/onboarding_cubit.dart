import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:car_house_app/features/onboarding/logic/onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit() : super(const OnboardingState());

  static const String hasSeenOnboardingKey = 'has_seen_onboarding';

  void onPageChanged(int index) {
    if (index == state.currentPage) {
      return;
    }
    emit(state.copyWith(currentPage: index));
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(hasSeenOnboardingKey, true);
    if (!isClosed) {
      emit(state.copyWith(isCompleted: true));
    }
  }
}
