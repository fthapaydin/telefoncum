import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/screens/home.dart';
import 'package:telefoncum/screens/login/login.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(textTheme).copyWith(
          bodyMedium: GoogleFonts.ubuntu(textStyle: textTheme.bodyMedium),
        ),
      ),
      home: LoaderOverlay(
        useDefaultLoading: false,
        overlayWidgetBuilder: (_) {
          return Center(
            child: SpinKitRing(
              color: HexColor("#55a3e6"),
              lineWidth: 4.0,
            ),
          );
        },
        child: Obx(() {
          final authController = Get.put(AuthController());
          return authController.isLogin.value
              ? const HomeScreen()
              : LoginScreen();
        }),
      ),
    );
  }
}
