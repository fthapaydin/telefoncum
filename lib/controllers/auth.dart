import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:telefoncum/helper/lib/helper/shared_preferences_helper.dart';
import 'package:telefoncum/models/user.dart';
import 'package:telefoncum/screens/login/login.dart';
import 'package:telefoncum/services/auth.dart';
import 'package:telefoncum/widgets/snackbar.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  
  RxBool isLogin = false.obs;
  String? token;
  Rx<User?> user = Rx<User?>(null);

  RxInt totalDevice = 0.obs;
  RxInt totalSoldDevice = 0.obs;
  RxInt totalWaitingDevice = 0.obs;

  RxInt totalEstimatedEarning = 0.obs;
  RxInt totalSoldEstimatedEarning = 0.obs;

  RxInt totalPurchased = 0.obs;
  RxInt totalSoldPurchased = 0.obs;

  @override
  void onInit() async {
    super.onInit();
    _authInit();
  }

  Future<void> _authInit() async {
    String storedToken = await SharedPreferencesHelper.getString("token") ?? "";
    bool storedIsLogin = await SharedPreferencesHelper.getBool("isLogin");
    String? userJson = await SharedPreferencesHelper.getString("user") ?? "";

    token = storedToken;
    isLogin.value = storedIsLogin;
    if (userJson != "") {
      user.value = User.fromJson(json.decode(userJson));
    }

    update();
  }

  Future<void> logout() async {
    isLogin.value = false;
    user.value = null;
    token = "";
    await SharedPreferencesHelper.remove("isLogin");
    await SharedPreferencesHelper.remove("user");
    await SharedPreferencesHelper.remove("token");
    Get.off(() => LoginScreen());
    Get.reset();
    update();
  }

  Future<Map<String, dynamic>> login(
    String username,
    String password,
    BuildContext context,
  ) async {
    try {
      context.loaderOverlay.show();
      final res = await _authService.login(username, password);

      if (res.statusCode == 200) {
        final Map<String, dynamic> resData = json.decode(res.body);
        final dynamic userData = resData['user'];
        final dynamic authToken = resData['token'];

        if (authToken != null) {
          bool storedIsLogin =
              await SharedPreferencesHelper.setBool("isLogin", true);
          String storedToken = await SharedPreferencesHelper.setString(
              "token", authToken.toString());
          String storedUser = await SharedPreferencesHelper.setString(
              "user", json.encode(userData));

          isLogin.value = storedIsLogin;
          token = storedToken.toString();
          user.value = User.fromJson(json.decode(storedUser));

          update();
          return {'operation': true};
        } else {
          print("login error");
          return {
            'operation': false,
            'message': 'Kullanıcı verileri alınamadı'
          };
        }
      } else {
        final resData = json.decode(res.body);
        final errorMessage = resData['message'] ?? 'Bir hata oluştu';
        return {'operation': false, 'message': errorMessage};
      }
    } catch (e) {
      print("login error exception : ${e.toString()}");
      return {'operation': false, 'message': 'Bir hata oluştu'};
    } finally {
      context.loaderOverlay.hide();
    }
  }

  Future<Map<String, dynamic>> register(
    String email,
    String username,
    String password,
    String name,
    String surname,
    String phone,
    BuildContext context,
  ) async {
    try {
      context.loaderOverlay.show();

      final res = await _authService.register(
        email: email,
        name: name,
        surname: surname,
        password: password,
        username: username,
        telephone: phone,
        //deviceData: deviceData,
      );

      if (res.statusCode == 200) {
        final Map<String, dynamic> resData = json.decode(res.body);
        if (resData['success'] == 1) {
          return {
            'operation': true,
            'message': 'Hesabınız başarıyla oluşturuldu, giriş yapabilirsiniz.'
          };
        } else {
          return {'operation': false, 'message': resData['message']};
        }
      } else {
        print(res.body);
        return {
          'operation': false,
          'message': "Kullanıcı adı veya email adresi zaten kullanılıyor."
        };
      }
    } catch (e) {
      print("login error exception : ${e.toString()}");
      return {'operation': false, 'message': 'Bir hata oluştu'};
    } finally {
      context.loaderOverlay.hide();
    }
  }

  Future<void> getStats(BuildContext context) async {
    try {
      context.loaderOverlay.show();

      final response = await _authService.getStats();

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData['success'] == 1) {
          totalDevice.value = responseData['data']['counts']['total_product'];
          totalSoldDevice.value =
              responseData['data']['counts']['total_sold_product'];
          totalWaitingDevice.value =
              responseData['data']['counts']['total_waiting_product'];

          totalEstimatedEarning.value =
              responseData['data']['earnings']['total_estimated_earning'];
          totalSoldEstimatedEarning.value =
              responseData['data']['earnings']['total_estimated_sold_earning'];

          totalPurchased.value =
              responseData['data']['purchased']['total_purchased'];
          totalSoldPurchased.value =
              responseData['data']['purchased']['total_sold_purchased'];
          user.value = User.fromJson(responseData['data']['user']);

          update();
        } else {
          showCustomSnackBar(
            title: "Hata",
            message: responseData['message'],
            isError: true,
          );
        }
      } else {
        print("user stats exception1: ${response.statusCode}");

        showCustomSnackBar(
          title: "Hata",
          message: "Teknik bir sorun oluştu!",
          isError: true,
        );
      }
    } catch (error) {
      print("user stats exception2: " + error.toString());
    } finally {
      context.loaderOverlay.hide();
    }
  }
}
