import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telefoncum/helper/lib/helper/shared_preferences_helper.dart';
import 'package:telefoncum/models/user.dart';
import 'package:telefoncum/services/auth.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  RxBool isLogin = false.obs;
  String? token;
  User? user;

  @override
  void onInit() async {
    super.onInit();
    _authInit();
  }

  void _authInit() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogin.value = prefs.getBool('isLogin') ?? false;
    token = prefs.getString("token");

    String? userJson = prefs.getString("user");
    if (userJson != null) {
      user = User.fromJson(json.decode(userJson));
    }

    print("[login] : ${isLogin.value}");
    print("[user] : ${user}");
    print("[token] : ${token}");
    update();
  }

  Future<void> logout() async {
    isLogin.value = false;
    await SharedPreferencesHelper.remove("isLogin");
    await SharedPreferencesHelper.remove("user");
    update();
  }

  Future<Map<String, dynamic>> login(
      String username, String password, BuildContext context) async {
    try {
      context.loaderOverlay.show();
      final res = await _authService.login(username, password);

      if (res.statusCode == 200) {
        final Map<String, dynamic> resData = json.decode(res.body);
        final dynamic userData = resData['user'];

        // Kullanıcı verilerinin kontrolü
        if (userData != null && userData is Map<String, dynamic>) {
          token = resData['token'];
          user = User.fromJson(userData);

          await SharedPreferencesHelper.setBool("isLogin", true);
          await SharedPreferencesHelper.setString("token", token!);
          await SharedPreferencesHelper.setString(
              "user", json.encode(userData));
          update();

          return {'operation': true};
        } else {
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
}
