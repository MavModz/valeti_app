import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:valeti_app/controllers/property_controller.dart';
import 'package:valeti_app/screens/home_screen.dart';
import 'package:valeti_app/screens/search_screen.dart';
import 'package:valeti_app/screens/splash_screen.dart';
import 'package:valeti_app/screens/about_screen.dart';
import 'package:valeti_app/screens/saved_screen.dart';
import 'package:valeti_app/screens/notifications_screen.dart';
import 'package:valeti_app/config/theme.dart';

/// Main shell tabs: instant switch (no slide) for bottom navigation.
Route<void> instantMainTabRoute(RouteSettings settings, Widget child) {
  return PageRouteBuilder<void>(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
}

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => PropertyController())],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      theme: ThemeData(
        fontFamily: AppFonts.primaryFont,
        scaffoldBackgroundColor: AppColors.backgroundColor,
        primaryColor: AppColors.primaryColor,
        colorScheme: ColorScheme.light(
          primary: AppColors.blackColor,
          onPrimary: AppColors.whiteColor,
          secondary: AppColors.whiteColor,
          onSecondary: AppColors.blackColor,
          surface: AppColors.whiteColor,
          onSurface: AppColors.blackColor,
          outline: AppColors.borderColor,
        ),
        dividerColor: AppColors.borderColor,
        textTheme: TextTheme(
          displayLarge: AppFonts.heading1,
          displayMedium: AppFonts.heading2,
          bodyLarge: AppFonts.bodyText,
          bodyMedium: AppFonts.secondaryText,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.whiteColor,
          foregroundColor: AppColors.blackColor,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.blackColor),
          titleTextStyle: AppFonts.bodyText.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.textColorPrimary,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.blackColor,
            foregroundColor: AppColors.whiteColor,
            textStyle: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            textStyle: TextStyle(fontFamily: AppFonts.primaryFont),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: TextStyle(fontFamily: AppFonts.primaryFont),
          hintStyle: TextStyle(
            fontFamily: AppFonts.primaryFont,
            color: AppColors.textColorSecondary,
          ),
        ),
        buttonTheme: ButtonThemeData(buttonColor: AppColors.primaryColor),
      ),
      routes: {
        '/': (context) => SplashScreen(),
        '/about': (context) => const AboutScreen(),
      },
      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case '/home':
            return instantMainTabRoute(settings, HomeScreen());
          case '/search':
            return instantMainTabRoute(settings, SearchScreen());
          case '/saved':
            return instantMainTabRoute(settings, const SavedScreen());
          case '/notifications':
            return instantMainTabRoute(
              settings,
              const NotificationsScreen(),
            );
          default:
            return null;
        }
      },
    );
  }
}
