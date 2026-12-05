import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/carhouse_bottom_nav_bar.dart';
import 'package:car_house_app/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:car_house_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:car_house_app/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:car_house_app/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:car_house_app/features/auth/presentation/screens/terms_screen.dart';
import 'package:car_house_app/features/bookings/logic/booking_cubit.dart';
import 'package:car_house_app/features/bookings/presentation/screens/active_ticket_screen.dart';
import 'package:car_house_app/features/bookings/presentation/screens/booking_checkout_screen.dart';
import 'package:car_house_app/features/bookings/presentation/screens/bookings_screen.dart';
import 'package:car_house_app/features/bookings/presentation/screens/select_floor_screen.dart';
import 'package:car_house_app/features/home/presentation/screens/garage_details_screen.dart';
import 'package:car_house_app/features/home/presentation/screens/home_screen.dart';
import 'package:car_house_app/features/notifications/presentation/screens/notification_settings_screen.dart';
import 'package:car_house_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:car_house_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:car_house_app/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/payment/presentation/screens/add_edit_card_screen.dart';
import 'package:car_house_app/features/payment/presentation/screens/payment_methods_screen.dart';
import 'package:car_house_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:car_house_app/features/profile/presentation/screens/favorite_garages_screen.dart';
import 'package:car_house_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:car_house_app/features/vehicles/presentation/screens/add_vehicle_screen.dart';
import 'package:car_house_app/features/vehicles/presentation/screens/vehicles_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: Routes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.terms,
        builder: (context, state) => const TermsScreen(),
      ),
      GoRoute(
        path: Routes.completeProfile,
        builder: (context, state) => const CompleteProfileScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.addVehicle,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is AddVehicleArgs) {
            return AddVehicleScreen(
              isOnboardingFlow: extra.isOnboardingFlow,
              vehicleToEdit: extra.vehicleToEdit,
            );
          }
          final isOnboarding = extra is bool
              ? extra
              : state.uri.queryParameters['onboarding'] == 'true';
          return AddVehicleScreen(isOnboardingFlow: isOnboarding);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.garageDetails,
        builder: (context, state) {
          final garageId = state.pathParameters['id'] ?? '';
          return GarageDetailsScreen(garageId: garageId);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.favoriteGarages,
        builder: (context, state) => const FavoriteGaragesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.notificationSettings,
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.paymentMethods,
        builder: (context, state) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.addEditCard,
        builder: (context, state) {
          final card = state.extra is PaymentCardModel
              ? state.extra as PaymentCardModel
              : null;
          return AddEditCardScreen(cardToEdit: card);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.selectFloor,
        builder: (context, state) {
          final garageId = state.pathParameters['garageId'] ?? '';
          return SelectFloorScreen(garageId: garageId);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.bookingCheckout,
        builder: (context, state) {
          final args = state.extra as BookingCheckoutArgs;
          return BookingCheckoutScreen(args: args);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.activeTicket,
        builder: (context, state) => const ActiveTicketScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _MainShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.bookings,
                builder: (context, state) => const BookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.vehicles,
                builder: (context, state) => const VehiclesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class MainShellTabScope extends InheritedWidget {
  const MainShellTabScope({
    super.key,
    required this.currentIndex,
    required super.child,
  });

  final int currentIndex;

  static int? maybeCurrentIndexOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<MainShellTabScope>()
        ?.currentIndex;
  }

  @override
  bool updateShouldNotify(covariant MainShellTabScope oldWidget) {
    return oldWidget.currentIndex != currentIndex;
  }
}

class _MainShellScaffold extends StatelessWidget {
  const _MainShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _onTicketTap(BuildContext context, SessionState sessionState) {
    if (sessionState is! SessionAuthenticated) {
      AppSnackBar.showInfo(
        context,
        'Sign in to access your active parking ticket',
      );
      context.push(Routes.signIn);
      return;
    }

    if (context.read<BookingCubit>().state.hasActiveBooking) {
      context.push(Routes.activeTicket);
      return;
    }

    navigationShell.goBranch(1);
    AppSnackBar.showInfo(context, 'No active ticket right now');
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = context.watch<SessionCubit>().state;
    final ticketStatus = sessionState is SessionAuthenticated
        ? sessionState.user.ticketStatus
        : TicketStatus.none;

    return Scaffold(
      extendBody: true,
      body: MainShellTabScope(
        currentIndex: navigationShell.currentIndex,
        child: navigationShell,
      ),
      bottomNavigationBar: ColoredBox(
        color: AppColors.transparent,
        child: CarHouseBottomNavBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _onDestinationSelected,
          ticketStatus: ticketStatus,
          onTicketTap: () => _onTicketTap(context, sessionState),
        ),
      ),
    );
  }
}
