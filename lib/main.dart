import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/screens/home.dart';
import 'package:telefoncum/screens/login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anasayfa',
      debugShowCheckedModeBanner: false,
      home: LoaderOverlay(
        useDefaultLoading: false,
        overlayWidgetBuilder: (_) {
          return Center(
            child: SpinKitRing(
              color: HexColor("#212121"),
              lineWidth: 4.0,
            ),
          );
        },
        child: Obx(() {
          final authController = Get.put(AuthController());
          return authController.isLogin.value
              ? const HomeScreen()
              : const LoginScreen();
        }),
      ),
    );
  }
}
