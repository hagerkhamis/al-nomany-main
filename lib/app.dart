import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/features/app_home/presentation/manger/toggle_cubit.dart';
import 'package:gyms/features/auth/register/presentation/manager/cubit/radio_cubit.dart';
import 'package:gyms/features/personal_account/presentation/manager/cubit/get_profile_cubit.dart';
import 'package:gyms/features/subscribtions/presentation/manager/pick_cubit/pick_date_cubit.dart';

import 'core/locale/app_localizations_setup.dart';
import 'core/utils/functions/setup_service_locator.dart';
import 'core/utils/routes/app_routes.dart';
import 'features/auth/fire_base_token/presentation/manger/token_cubit.dart';
import 'features/bottom_nav/presentation/manger/cubit/bottom_nav_cubit.dart';
import 'features/splash/presentation/manger/locale_cubit/locale_cubit.dart';

class FingerPrint extends StatelessWidget {
  const FingerPrint({super.key});

  @override
  Widget build(BuildContext context) {
    // final GlobalKey<NavigatorState> navigatorKey =
    //     GlobalKey(debugLabel: "Main Navigator");

    //  mNotificationSettings.registerNotification(context, navigatorKey);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<BottomNavCubit>(),
        ),
        BlocProvider(
          create: (_) => getIt<LocaleCubit>(),
        ),
        BlocProvider(
          create: (_) => getIt<TokenCubit>(),
        ),
       
        BlocProvider(
          create: (_) => getIt<PickDateCubit>(),
        ),
        BlocProvider(
          create: (_) => getIt<ToggleCubit>(),
        ),
        BlocProvider(
          create: (_) => getIt<GetProfileCubit>(),
        ),
        BlocProvider(create: (_) => getIt<RadioCubit>()),
      ],
      child: BlocBuilder<LocaleCubit, LocaleState>(
        buildWhen: (previousState, currentState) =>
            previousState != currentState,
        builder: (_, localeState) {
          // Ensure locale is never null
          final currentLocale = localeState.locale;
          
          return ScreenUtilInit(
            designSize: const Size(360, 690),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) {
              return MaterialApp(
                // navigatorKey: navigatorKey,
                initialRoute: initialRoute,
                locale: currentLocale,
                onGenerateRoute: AppRoutes.onGenerateRoute,
                supportedLocales: AppLocalizationsSetup.supportedLocales,
                localeResolutionCallback:
                    AppLocalizationsSetup.localeResolutionCallback,
                localizationsDelegates:
                    AppLocalizationsSetup.localizationsDelegates,
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  useMaterial3: true,
                  scaffoldBackgroundColor: kBackgroundColorLight,
                  primaryColor: kPrimaryColor,
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: kPrimaryColor,
                    primary: kPrimaryColor,
                    secondary: kSecondaryColor,
                    error: kErrorColor,
                    surface: kCardBackgroundColor,
                  ),
                  fontFamily: "ElMessiri",
                  textTheme: TextTheme(
                    displayLarge: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: kTextColorDark,
                      letterSpacing: -0.5,
                    ),
                    displayMedium: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: kTextColorDark,
                      letterSpacing: -0.5,
                    ),
                    displaySmall: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: kTextColorDark,
                    ),
                    headlineMedium: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: kTextColorDark,
                    ),
                    titleLarge: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: kTextColorDark,
                    ),
                    titleMedium: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: kTextColorDark,
                    ),
                    titleSmall: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: kTextColorDark,
                    ),
                    bodyLarge: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      color: kTextColor,
                    ),
                    bodyMedium: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: kTextColor,
                    ),
                    bodySmall: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: kTextColorLight,
                    ),
                    labelLarge: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: kTextColorDark,
                    ),
                  ),
                  appBarTheme: AppBarTheme(
                    elevation: 0,
                    centerTitle: false,
                    backgroundColor: kCardBackgroundColor,
                    foregroundColor: kTextColorDark,
                    titleTextStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: kTextColorDark,
                      fontFamily: "ElMessiri",
                    ),
                    iconTheme: const IconThemeData(
                      color: kTextColorDark,
                      size: 24,
                    ),
                  ),
                  cardTheme: CardThemeData(
                    elevation: 2,
                    shadowColor: Colors.black.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    color: kCardBackgroundColor,
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: ElevatedButton.styleFrom(
                      elevation: 2,
                      shadowColor: kPrimaryColor.withOpacity(0.3),
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: "ElMessiri",
                      ),
                    ),
                  ),
                  inputDecorationTheme: InputDecorationTheme(
                    filled: true,
                    fillColor: kCardBackgroundColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: kBorderColor,
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: kBorderColor,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: kBorderColorFocused,
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: kErrorColor,
                        width: 1.5,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: kErrorColor,
                        width: 2,
                      ),
                    ),
                    labelStyle: const TextStyle(
                      color: kTextColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    hintStyle: const TextStyle(
                      color: kTextColorLight,
                      fontSize: 14,
                    ),
                  ),
                  progressIndicatorTheme: ProgressIndicatorThemeData(
                    color: kPrimaryColor,
                    linearTrackColor: kPrimaryColor.withOpacity(0.2),
                    circularTrackColor: kPrimaryColor.withOpacity(0.2),
                  ),
                  dividerTheme: DividerThemeData(
                    color: kBorderColor,
                    thickness: 1,
                    space: 1,
                  ),
                ),

                // ThemeData.dark().copyWith(
                //   scaffoldBackgroundColor: kPrimaryColor,
                //   textTheme:
                //       GoogleFonts.montserratTextTheme(ThemeData.dark().textTheme),
                // ),
              );
            },
          );
        },
      ),
    );
  }
}
