import 'package:car_house_app/core/routing/app_router.dart';
import 'package:car_house_app/core/services/local_notification_service.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_theme.dart';
import 'package:car_house_app/core/theme/theme_cubit.dart';
import 'package:car_house_app/features/bookings/logic/booking_cubit.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/notifications/logic/notification_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await LocalNotificationService.instance.init();
  final sharedPreferences = await SharedPreferences.getInstance();
  runApp(CarHouseApp(sharedPreferences: sharedPreferences));
}

class CarHouseApp extends StatelessWidget {
  const CarHouseApp({super.key, this.sharedPreferences});

  final SharedPreferences? sharedPreferences;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(prefs: sharedPreferences)..loadTheme(),
        ),
        BlocProvider<SessionCubit>(create: (_) => SessionCubit()),
        BlocProvider<HomeCubit>(create: (_) => HomeCubit()),
        BlocProvider<BookingCubit>(create: (_) => BookingCubit()),
        BlocProvider<NotificationCubit>(create: (_) => NotificationCubit()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return BlocListener<SessionCubit, SessionState>(
            listenWhen: (previous, current) =>
                previous.runtimeType != current.runtimeType ||
                (previous is SessionAuthenticated &&
                    current is SessionAuthenticated &&
                    previous.user.id != current.user.id),
            listener: (context, sessionState) {
              final bookingCubit = context.read<BookingCubit>();
              final homeCubit = context.read<HomeCubit>();
              if (sessionState is SessionAuthenticated) {
                bookingCubit.loadUserBookings(sessionState.user.id);
                final derivedStatus = bookingCubit.state.derivedTicketStatus;
                if (sessionState.user.ticketStatus != derivedStatus) {
                  context.read<SessionCubit>().updateTicketStatus(derivedStatus);
                }
              } else {
                bookingCubit.clearBookings();
                homeCubit.clearFavorites();
              }
            },
            child: BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return MaterialApp.router(
                  title: 'CarHouse',
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeMode,
                  routerConfig: AppRouter.router,
                  builder: (context, appChild) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final iconBrightness =
                        isDark ? Brightness.light : Brightness.dark;
                    return AnnotatedRegion<SystemUiOverlayStyle>(
                      value: SystemUiOverlayStyle(
                        statusBarColor: AppColors.transparent,
                        statusBarIconBrightness: iconBrightness,
                        statusBarBrightness:
                            isDark ? Brightness.dark : Brightness.light,
                        systemNavigationBarColor: AppColors.transparent,
                        systemNavigationBarDividerColor: AppColors.transparent,
                        systemNavigationBarContrastEnforced: false,
                        systemNavigationBarIconBrightness: iconBrightness,
                      ),
                      child: appChild ?? const SizedBox.shrink(),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
