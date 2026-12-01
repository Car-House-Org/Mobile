import 'package:car_house_app/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:car_house_app/features/vehicles/data/repositories/mock_vehicle_repository.dart';
import 'package:car_house_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Home Garages, Garage Details, Guest Gates, Grouped Profile, Mock Sign In, and Registration Flow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      MockAuthRepository.instance.resetForTesting();
      MockVehicleRepository.instance.resetForTesting();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(CarHouseApp(sharedPreferences: prefs));
      await tester.pump();

      expect(find.text('Powered by SystemsWizards'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('El Shorouk City'), findsOneWidget);
      expect(find.text('El Shorouk Garage'), findsOneWidget);
      expect(find.text('Panorama Mall Garage'), findsOneWidget);

      await tester.tap(find.text('Panorama Mall Garage'));
      await tester.pumpAndSettle();

      expect(find.text('Garage Details'), findsOneWidget);
      expect(find.text('Garage Full'), findsOneWidget);
      expect(find.text('Mohsen Amr'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bookings'));
      await tester.pumpAndSettle();
      expect(find.text('Sign In to View Bookings'), findsOneWidget);

      await tester.tap(find.text('Vehicles'));
      await tester.pumpAndSettle();
      expect(find.text('Manage Your Vehicles'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to CarHouse'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      final signInFields = find.byType(TextFormField);
      await tester.enterText(signInFields.at(0), 'hisham@gmail.com');
      await tester.enterText(signInFields.at(1), '123456789');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('HN'), findsOneWidget);
      expect(find.text('Hisham Nasser'), findsWidgets);
      expect(find.text('+201012345678'), findsOneWidget);

      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to CarHouse'), findsOneWidget);

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      final signUpFields = find.byType(TextFormField);
      await tester.enterText(signUpFields.at(0), 'Omar');
      await tester.enterText(signUpFields.at(1), 'Ali');
      await tester.enterText(signUpFields.at(2), 'omar@gmail.com');
      await tester.enterText(signUpFields.at(3), 'StrongPass1!');
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Complete Your Profile'), findsOneWidget);
      final profileFields = find.byType(TextFormField);
      await tester.enterText(profileFields.at(0), '01098765432');
      await tester.tap(profileFields.at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Add New Vehicle'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left));
      await tester.pumpAndSettle();
      expect(find.text('Complete Your Profile'), findsOneWidget);
      expect(find.text('1098765432'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      final plateBoxes = find.byType(TextField);
      await tester.enterText(plateBoxes.at(0), 's');
      await tester.enterText(plateBoxes.at(3), '7');
      await tester.pump();

      await tester.enterText(find.byType(TextFormField), 'Kia Sportage');
      await tester.ensureVisible(find.text('Save Vehicle'));
      await tester.tap(find.text('Save Vehicle'));
      await tester.pumpAndSettle();

      expect(find.text('El Shorouk City'), findsOneWidget);

      await tester.tap(find.text('Vehicles'));
      await tester.pumpAndSettle();
      expect(find.text('Kia Sportage'), findsOneWidget);
      expect(find.text('S 7'), findsOneWidget);
    },
  );
}
