import 'package:car_house_app/core/constants/app_assets.dart';

class OnboardingPageModel {
  const OnboardingPageModel({
    required this.imagePath,
    required this.title,
    required this.subtitle,
  });

  final String imagePath;
  final String title;
  final String subtitle;

  static const List<OnboardingPageModel> items = [
    OnboardingPageModel(
      imagePath: AppAssets.onboarding1,
      title: 'Find Nearby Garages',
      subtitle:
          'Find available spots nearby in real time and book your space in seconds.',
    ),
    OnboardingPageModel(
      imagePath: AppAssets.onboarding2,
      title: 'Seamless Smart Gate Entry',
      subtitle:
          'Drive right in with plate recognition and your instant QR parking pass.',
    ),
    OnboardingPageModel(
      imagePath: AppAssets.onboarding3,
      title: 'Pay & Track Effortlessly',
      subtitle:
          'Pay securely via Card, Wallet, or InstaPay and manage all your vehicles.',
    ),
  ];
}
