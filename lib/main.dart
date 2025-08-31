import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:valeti_app/controllers/property_controller.dart';
import 'package:valeti_app/screens/home_screen.dart';
import 'package:valeti_app/screens/search_screen.dart';
import 'package:valeti_app/screens/splash_screen.dart';
import 'package:valeti_app/config/theme.dart';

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
        primaryColor: AppColors.primaryColor,
        colorScheme: ColorScheme.light(
          primary: AppColors.primaryColor,
          secondary: AppColors.secondaryColor,
        ),
        textTheme: TextTheme(
          displayLarge: AppFonts.heading1,
          displayMedium: AppFonts.heading2,
          bodyLarge: AppFonts.bodyText,
          bodyMedium: AppFonts.secondaryText,
        ),
        buttonTheme: ButtonThemeData(buttonColor: AppColors.primaryColor),
      ),
      routes: {
        '/': (context) => SplashScreen(),
        '/home': (context) => HomeScreen(),
        '/search': (context) => SearchScreen(),
      },
    );
  }
}
