import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:market_app/ui/screens/home_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      splash: LottieBuilder.asset('assets/animation/shopping cart.json'),
      splashTransition: SplashTransition.fadeTransition,
      duration: 2000,
      nextScreen:  HomeScreen(),
      backgroundColor: Colors.blueGrey,
      splashIconSize: 250,
    );
  }
}
