import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:telefoncum/authentication/login_page.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/fragments/dashboard_of_fragments.dart';
import 'package:telefoncum/langauge.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  GetStorage box = GetStorage();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      translations: Dil(),
      locale: box.read("dil") == null
          ? Get.deviceLocale
          : box.read("dil") == "tr"
              ? Dil.tr
              : Dil.en,
      fallbackLocale: Dil.varsayilan,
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
              ? DashboardOfFragments()
              : const LoginScreen();
        }),
      ),
    );
  }
}
