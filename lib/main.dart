import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:telefoncum/screens/login/login.dart';

import 'screens/instructions/onboarding_screen.dart';
import 'screens/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isFirstLaunch = GetStorage().read('isFirstLaunch') ?? true;
    final isLoggedIn = GetStorage().read('isLoggedIn') ?? false;

    Widget initialScreen;
    if (isFirstLaunch) {
      initialScreen = OnboardingScreen();
    } else {
      initialScreen = isLoggedIn ? HomeScreen() : LoginScreen();
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: initialScreen,
    );
  }
}
