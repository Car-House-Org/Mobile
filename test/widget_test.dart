import 'package:car_house_app/core/routing/app_router.dart';
import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:car_house_app/features/bookings/data/repositories/mock_booking_repository.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/payment/data/repositories/mock_payment_repository.dart';
import 'package:car_house_app/features/payment/presentation/widgets/card_brand_logo.dart';
import 'package:car_house_app/features/vehicles/data/egyptian_car_catalog.dart';
import 'package:car_house_app/features/vehicles/data/repositories/mock_vehicle_repository.dart';
import 'package:car_house_app/features/vehicles/presentation/screens/vehicles_screen.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/vehicle_color_selector.dart';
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
      addTearDown(() {
        AppSnackBar.dismissCurrent(immediate: true);
        tester.view.reset();
      });

      MockAuthRepository.instance.resetForTesting();
      MockGarageRepository.instance.resetForTesting();
      MockBookingRepository.instance.resetForTesting();
      MockVehicleRepository.instance.resetForTesting();
      MockPaymentRepository.instance.resetForTesting();
      VehiclesScreen.resetTutorialForTesting();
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
      await tester.enterText(find.byType(TextField).last, 'shr');
      await tester.pumpAndSettle();
      expect(find.text('Nasr City'), findsNothing);
      await tester.enterText(find.byType(TextField).last, '');
      await tester.pumpAndSettle();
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
      await tester.pump();
      expect(
        find.text('Please sign in to save garages to your favorites'),
        findsOneWidget,
      );
      expect(find.byIcon(IconsaxPlusBold.heart), findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open in Map'));
      await tester.pumpAndSettle();
      expect(find.text('Panorama Mall Garage'), findsOneWidget);
      expect(find.byIcon(IconsaxPlusBold.element_3), findsOneWidget);

      await tester.tap(find.text('Vehicles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      final signInFields = find.byType(TextFormField);
      await tester.enterText(signInFields.at(0), 'hisham@gmail.com');
      await tester.enterText(signInFields.at(1), '123456789');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Quick Swipe Actions'), findsNothing);

      await tester.tap(find.byIcon(IconsaxPlusBold.element_3));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Panorama Mall Garage'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(IconsaxPlusLinear.heart));
      await tester.pumpAndSettle();
      expect(find.byIcon(IconsaxPlusBold.heart), findsOneWidget);
      await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Personal Information'), findsNothing);
      expect(find.text('My Vehicles'), findsNothing);
      expect(find.text('Edit Profile'), findsNothing);
      expect(find.text('H'), findsOneWidget);
      expect(find.text('Favorite Garages'), findsOneWidget);
      expect(find.text('Payment Methods'), findsOneWidget);

      await tester.tap(find.text('Favorite Garages'));
      await tester.pumpAndSettle();
      expect(find.text('Panorama Mall Garage'), findsOneWidget);
      expect(find.text('Full'), findsWidgets);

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
      final cardSwitch = tester.widget<Switch>(find.byType(Switch));
      expect(cardSwitch.value, isFalse);
      expect(cardSwitch.onChanged, isNotNull);
      final cardFields = find.byType(TextFormField);
      await tester.enterText(cardFields.at(0), '5078123456789012');
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is CardBrandLogo && w.brand == CardBrand.meeza,
        ),
        findsOneWidget,
      );
      await tester.enterText(cardFields.at(0), '5412751234123456');
      await tester.enterText(cardFields.at(1), 'Hisham Nasser');
      await tester.enterText(cardFields.at(2), '1229');
      await tester.enterText(cardFields.at(3), '123');
      await tester.ensureVisible(find.text('Save Card'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Card'));
      await tester.pumpAndSettle();

      expect(find.text('•••• •••• •••• 3456'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is CardBrandLogo && w.brand == CardBrand.mastercard,
        ),
        findsOneWidget,
      );
      expect(detectCardBrand('5078123456789012'), CardBrand.meeza);
      expect(detectCardBrand('2221123456789012'), CardBrand.mastercard);
      expect(detectCardBrand('4242123456789012'), CardBrand.visa);

      await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(IconsaxPlusLinear.edit_2).first);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Save Changes'),
            )
            .onPressed,
        isNull,
      );
      final editProfileFields = find.byType(TextFormField);
      await tester.enterText(editProfileFields.at(0), 'Hesham');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Save Changes'),
            )
            .onPressed,
        isNotNull,
      );
      await tester.ensureVisible(find.text('Save Changes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Hesham Nasser'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vehicles'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Quick Swipe Actions'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      await tester.drag(find.text('Hyundai Elantra'), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Edit Vehicle'), findsOneWidget);
      expect(find.text('Update Vehicle'), findsOneWidget);
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Update Vehicle'),
            )
            .onPressed,
        isNull,
      );
      expect(
        EgyptianCarCatalog.validateCustomModel('aaa'),
        isNotNull,
      );
      expect(
        EgyptianCarCatalog.validateCustomModel('Yaris Hatchback'),
        isNull,
      );
      await tester.tap(
        find
            .descendant(
              of: find.byType(VehicleColorSelectorCard),
              matching: find.byType(GestureDetector),
            )
            .at(2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Silver'), findsOneWidget);
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Update Vehicle'),
            )
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.text('Hyundai Elantra'));
      await tester.pumpAndSettle();
      expect(find.text('Select Vehicle Model'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'tucson');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hyundai Tucson'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Update Vehicle'),
            )
            .onPressed,
        isNotNull,
      );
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

  testWidgets(
    'Floor-based booking flow: SelectFloor, Checkout, Spot Decrement, and Double-Booking Guard',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        AppSnackBar.dismissCurrent(immediate: true);
        tester.view.reset();
      });

      MockAuthRepository.instance.resetForTesting();
      MockGarageRepository.instance.resetForTesting();
      MockBookingRepository.instance.resetForTesting();
      MockVehicleRepository.instance.resetForTesting();
      MockPaymentRepository.instance.resetForTesting();
      VehiclesScreen.resetTutorialForTesting();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(CarHouseApp(sharedPreferences: prefs));
      AppRouter.router.go(Routes.home);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vehicles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      final signInFields = find.byType(TextFormField);
      await tester.enterText(signInFields.at(0), 'hisham@gmail.com');
      await tester.enterText(signInFields.at(1), '123456789');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Quick Swipe Actions'), findsNothing);

      await tester.enterText(find.byType(TextField), 'shr');
      await tester.pumpAndSettle();
      expect(find.text('El Shorouk Garage'), findsOneWidget);
      expect(find.text('Sky Plaza Parking'), findsNothing);

      await tester.enterText(find.byType(TextField), 'ccp');
      await tester.pumpAndSettle();
      expect(find.text('City Center Parking'), findsOneWidget);
      expect(find.text('El Shorouk Garage'), findsNothing);

      await tester.tap(find.byIcon(IconsaxPlusBold.map_1));
      await tester.pumpAndSettle();
      expect(find.text('City Center Parking'), findsOneWidget);
      expect(find.text('15 EGP/hr'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'gree');
      await tester.pumpAndSettle();
      expect(find.text('Green Plaza Parking'), findsOneWidget);
      expect(find.text('20 EGP/hr'), findsOneWidget);
      expect(find.text('Full'), findsNothing);
      expect(find.text('25 EGP'), findsNothing);
      await tester.tap(find.byIcon(IconsaxPlusBold.element_3));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'بانوراما');
      await tester.pumpAndSettle();
      expect(find.text('Panorama Mall Garage'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'el');
      await tester.pumpAndSettle();
      expect(find.text('El Shorouk Garage'), findsOneWidget);
      expect(find.text('Sky Plaza Parking'), findsNothing);

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();

      expect(find.text('El Shorouk Garage'), findsOneWidget);
      expect(find.textContaining('14 spots left'), findsOneWidget);

      await tester.tap(find.text('El Shorouk Garage'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Book Now'));
      await tester.pumpAndSettle();

      expect(find.text('Select Floor'), findsOneWidget);
      expect(find.text('Ground Floor'), findsOneWidget);
      expect(find.text('Full'), findsOneWidget);
      expect(find.text('Floor 1'), findsOneWidget);
      expect(find.text('6 / 20 spots'), findsOneWidget);
      expect(find.text('Hyundai Elantra'), findsOneWidget);

      await tester.tap(find.text('Ground Floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to Checkout'));
      await tester.pumpAndSettle();
      expect(find.text('Booking Summary'), findsNothing);

      await tester.tap(find.text('Floor 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to Checkout'));
      await tester.pumpAndSettle();

      expect(find.text('Booking Summary'), findsOneWidget);
      expect(find.text('Reservation Deposit (1 hr)'), findsOneWidget);
      expect(find.text('25 EGP'), findsWidgets);
      expect(find.text('•••• 4242'), findsOneWidget);

      await tester.tap(find.text('Confirm & Pay'));
      await tester.pumpAndSettle();

      expect(find.text('Parking Ticket'), findsOneWidget);
      expect(find.textContaining('CH-'), findsOneWidget);
      expect(find.text('Reserved • Waiting for Gate Entry'), findsOneWidget);
      expect(find.text('Arrival Window Remaining'), findsOneWidget);
      expect(find.text('Simulate Gate Entry'), findsOneWidget);
      expect(find.text('Extend Arrival'), findsOneWidget);

      await tester.ensureVisible(find.text('Extend Arrival'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Extend Arrival'));
      await tester.pumpAndSettle();
      expect(find.text('Extend Arrival Window'), findsOneWidget);
      await tester.tap(find.text('+30'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm Extension'));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Extended (+30m)'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left));
      await tester.pumpAndSettle();

      expect(find.text('Bookings'), findsWidgets);
      expect(find.text('Active Session'), findsOneWidget);
      expect(find.text('Booking History'), findsOneWidget);
      expect(find.text('View Ticket & QR'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.textContaining('13 spots left'), findsOneWidget);

      await tester.tap(find.text('Book').first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'You already have an active booking. Complete or cancel it first.',
        ),
        findsOneWidget,
      );
      expect(find.text('Select Floor'), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(IconsaxPlusLinear.ticket));
      await tester.pumpAndSettle();
      expect(find.text('Parking Ticket'), findsOneWidget);

      await tester.ensureVisible(find.text('Simulate Gate Entry'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simulate Gate Entry'));
      await tester.pumpAndSettle();

      expect(find.text('Active Session • Parked'), findsOneWidget);
      expect(find.text('Parking Duration'), findsOneWidget);
      expect(find.text('End Parking & Exit'), findsOneWidget);

      await tester.ensureVisible(find.text('End Parking & Exit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('End Parking & Exit'));
      await tester.pumpAndSettle();

      expect(find.text('Parking Completed'), findsOneWidget);
      expect(find.text('Rate Your Experience'), findsOneWidget);
      await tester.ensureVisible(find.text('Submit Review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Review'));
      await tester.pump();
      expect(
        find.text(
          'Please select a star rating to submit your review, or tap Skip',
        ),
        findsOneWidget,
      );
      expect(find.text('Parking Completed'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.star_rounded).last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'Great covered garage!',
      );
      await tester.ensureVisible(find.text('Submit Review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Review'));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.text('Active Session'), findsNothing);
      expect(find.text('Booking History'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.textContaining('Booked:'), findsOneWidget);
      expect(find.textContaining('Entry:'), findsOneWidget);
      expect(find.textContaining('Duration:'), findsOneWidget);
      expect(find.text('Book Again'), findsOneWidget);

      await tester.tap(find.text('Book Again'));
      await tester.pumpAndSettle();
      expect(find.textContaining('14 spots left'), findsOneWidget);
      expect(find.text('Reviews (4)'), findsOneWidget);
      expect(find.text('"Great covered garage!"'), findsOneWidget);

      await tester.tap(find.byIcon(IconsaxPlusLinear.arrow_left));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('5'), findsOneWidget);
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Parking Completed'), findsOneWidget);
      expect(find.text('Gate Opened • Session Active'), findsOneWidget);
      expect(find.text('Arrival Window Extended'), findsOneWidget);
      expect(find.textContaining('Booking Confirmed • '), findsOneWidget);
      await tester.tap(find.text('Mark all as read'));
      await tester.pumpAndSettle();
      expect(find.text('Mark all as read'), findsNothing);

      await tester.tap(find.byIcon(IconsaxPlusLinear.setting_2));
      await tester.pumpAndSettle();
      expect(find.text('Notification Settings'), findsOneWidget);
      expect(find.text('Booking Updates'), findsOneWidget);
      expect(find.text('Arrival Reminders'), findsOneWidget);
      expect(find.text('Promotional Offers'), findsOneWidget);
    },
  );
}
