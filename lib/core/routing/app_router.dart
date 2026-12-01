import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/widgets/carhouse_bottom_nav_bar.dart';
import 'package:car_house_app/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:car_house_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:car_house_app/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:car_house_app/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:car_house_app/features/auth/presentation/screens/terms_screen.dart';
import 'package:car_house_app/features/bookings/presentation/screens/bookings_screen.dart';
import 'package:car_house_app/features/home/presentation/screens/garage_details_screen.dart';
import 'package:car_house_app/features/home/presentation/screens/home_screen.dart';
import 'package:car_house_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:car_house_app/features/onboarding/presentation/screens/splash_screen.dart';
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
        path: Routes.terms,
        builder: (context, state) => const TermsScreen(),
      ),
      GoRoute(
        path: Routes.completeProfile,
        builder: (context, state) => const CompleteProfileScreen(),
      ),
      GoRoute(
        path: Routes.addVehicle,
        builder: (context, state) {
          final isOnboarding = state.extra is bool
              ? state.extra as bool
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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Sign in to access your active parking ticket'),
          ),
        );
      context.push(Routes.signIn);
      return;
    }

    final message = sessionState.user.hasActiveTicket
        ? 'Active parking pass view coming soon'
        : 'No active parking ticket';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = context.watch<SessionCubit>().state;
    final hasActiveTicket = sessionState is SessionAuthenticated &&
        sessionState.user.hasActiveTicket;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: ColoredBox(
        color: AppColors.transparent,
        child: CarHouseBottomNavBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _onDestinationSelected,
          ticketStatus: hasActiveTicket
              ? TicketStatus.active
              : TicketStatus.none,
          onTicketTap: () => _onTicketTap(context, sessionState),
        ),
      ),
    );
  }
}
