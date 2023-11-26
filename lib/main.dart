
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:telefoncum/authentication/login_page.dart';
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
    print(Get.locale);
    return GetMaterialApp(
      translations: Dil(),
      locale: box.read("dil") == null
          ? Get.deviceLocale
          : box.read("dil") == "tr"
              ? Dil.tr
              : Dil.en,
      fallbackLocale: Dil.varsayilan,
      debugShowCheckedModeBanner: false,
      home: box.read('token') == null ? LoginScreen() : DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
      ),
      body: Center(
        child: Text('Welcome to the App!'),
      ),
    );
  }
}