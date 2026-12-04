import 'package:car_house_app/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:car_house_app/features/payment/data/repositories/mock_payment_repository.dart';
import 'package:car_house_app/features/vehicles/data/repositories/mock_vehicle_repository.dart';
import 'package:car_house_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Full flow: Home stars, Favorites sync, Edit Profile, Payment Cards, Edit Vehicle, and Sign Out Sheet',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      MockAuthRepository.instance.resetForTesting();
      MockVehicleRepository.instance.resetForTesting();
      MockPaymentRepository.instance.resetForTesting();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(CarHouseApp(sharedPreferences: prefs));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.star_rounded), findsWidgets);
      expect(find.byIcon(IconsaxPlusBold.star_1), findsNothing);
      expect(find.text('El Shorouk City'), findsOneWidget);

      await tester.tap(find.text('El Shorouk City'));
      await tester.pumpAndSettle();
      expect(find.text('Select Location'), findsOneWidget);
      expect(find.text('Use Current Location'), findsOneWidget);
      await tester.tap(find.text('Nasr City'));
      await tester.pumpAndSettle();
      expect(find.text('Citystars Smart Garage'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusBold.map_1));
      await tester.pumpAndSettle();
      expect(find.text('30 EGP'), findsOneWidget);
      await tester.tap(find.text('30 EGP'));
      await tester.pumpAndSettle();
      expect(find.text('Citystars Smart Garage'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusBold.element_3));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nasr City'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('El Shorouk City'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Panorama Mall Garage'));
      await tester.pumpAndSettle();
      expect(find.text('Garage Details'), findsOneWidget);
      expect(find.text('Open in Map'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusLinear.heart));
      await tester.pumpAndSettle();
      expect(find.byIcon(IconsaxPlusBold.heart), findsOneWidget);

      await tester.tap(find.text('Open in Map'));
      await tester.pumpAndSettle();
      expect(find.text('Panorama Mall Garage'), findsOneWidget);
      expect(find.byIcon(IconsaxPlusBold.element_3), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      final signInFields = find.byType(TextFormField);
      await tester.enterText(signInFields.at(0), 'hisham@gmail.com');
      await tester.enterText(signInFields.at(1), '123456789');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Personal Information'), findsNothing);
      expect(find.text('My Vehicles'), findsNothing);
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Favorite Garages'), findsOneWidget);
      expect(find.text('Payment Methods'), findsOneWidget);

      await tester.tap(find.text('Favorite Garages'));
      await tester.pumpAndSettle();
      expect(find.text('Panorama Mall Garage'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusBold.heart));
      await tester.pumpAndSettle();
      expect(find.text('No Favorite Garages Yet'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Payment Methods'));
      await tester.pumpAndSettle();
      expect(find.text('•••• •••• •••• 4242'), findsOneWidget);

      await tester.tap(find.text('Add New Card'));
      await tester.pumpAndSettle();
      final cardFields = find.byType(TextFormField);
      await tester.enterText(cardFields.at(0), '5412751234123456');
      await tester.enterText(cardFields.at(1), 'Hisham Nasser');
      await tester.enterText(cardFields.at(2), '1229');
      await tester.enterText(cardFields.at(3), '123');
      await tester.ensureVisible(find.text('Save Card'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Card'));
      await tester.pumpAndSettle();

      expect(find.text('•••• •••• •••• 3456'), findsOneWidget);
      expect(find.text('MASTERCARD'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      final editProfileFields = find.byType(TextFormField);
      await tester.enterText(editProfileFields.at(0), 'Hesham');
      await tester.ensureVisible(find.text('Save Changes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Hesham Nasser'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vehicles'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(IconsaxPlusLinear.edit_2).first);
      await tester.pumpAndSettle();
      expect(find.text('Edit Vehicle'), findsOneWidget);
      expect(find.text('Update Vehicle'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Hyundai Tucson');
      await tester.ensureVisible(find.text('Update Vehicle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update Vehicle'));
      await tester.pumpAndSettle();
      expect(find.text('Hyundai Tucson'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();

      expect(
        find.text('Are you sure you want to sign out of your CarHouse account?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Hesham Nasser'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out').last);
      await tester.pumpAndSettle();
      expect(find.text('Welcome to CarHouse'), findsOneWidget);
    },
  );
}
