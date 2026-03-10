import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:market_app/data/repository/grocery_repository.dart';
import 'package:market_app/ui/screens/splah_screen.dart';
import 'package:market_app/utils/constance/constants_widget.dart';
import 'package:market_app/utils/styles/colors.dart';
import 'package:market_app/utils/styles/styles.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => GroceryRepository()
            ..loadCategories()
            ..loadLists(),
        ),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.green,
            appBarTheme: AppBarTheme(
              elevation: 0,
              backgroundColor: Colors.white,
              titleTextStyle: TextStyle(
                color: Colors.green,
                fontSize: appBarTitleFontSize,
                fontWeight: appBarTitleFontWeight,
              ),
              iconTheme: const IconThemeData(color: Colors.black87),
            ),
            scaffoldBackgroundColor: Colors.white,
            floatingActionButtonTheme: const FloatingActionButtonThemeData(
              backgroundColor: Colors.green,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Colors.green,
              unselectedItemColor: Colors.black87,
              backgroundColor: Colors.white,
              elevation: 20,
            ),
            textTheme: TextTheme(
              bodyMedium: TextStyle(color: lightModeTextColor),
            ),
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.green,
            scaffoldBackgroundColor: HexColor('333739'),
            appBarTheme: AppBarTheme(
              backgroundColor: HexColor('333739'),
              elevation: 0,
              titleTextStyle: TextStyle(
                color: Colors.greenAccent,
                fontSize: appBarTitleFontSize,
                fontWeight: appBarTitleFontWeight,
              ),
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Colors.greenAccent,
              unselectedItemColor: Colors.white,
              backgroundColor: Colors.black87,
              elevation: 20,
            ),
            textTheme: TextTheme(
              bodyMedium: TextStyle(color: darkModeTextColor),
            ),
          ),
          themeMode: themeProvider.isDark ? ThemeMode.dark : ThemeMode.light,
          home: const SplashScreen(),
        );
      },
    );
  }
}
