import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telefoncum/authentication/register_page.dart';
import 'package:telefoncum/fragments/dashboard_of_fragments.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isPasswordVisible = false;
  bool rememberMe = false; // Added
  String errorMessage = '';
  String currentUser = '';
  String telephone = '';
  String email = '';
  String username = '';

  final String apiUrl = "https://alikvkli.dev/api";

  @override
  void initState() {
    super.initState();
    _checkLoggedIn();
  }

  Future<void> _checkLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token != null) {
      setState(() {
        currentUser = '${prefs.getString('currentUser') ?? ''}';
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardOfFragments(
            token: token,
            apiUrl: apiUrl,
            currentUser: currentUser,
            email: email,
            telephone: telephone,
            username: username,
          ),
        ),
      );
    }
  }

  Future<void> _login() async {
    final Map<String, String> data = {
      'username': usernameController.text,
      'password': passwordController.text,
    };

    try {
      final http.Response response = await http.post(
        Uri.parse('$apiUrl/oauth/login'),
        body: data,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final String token = responseData['token'];
        String name = responseData['user']['name'];
        String surname = responseData['user']['surname'];
        String email = responseData['user']['email'];
        String telephone = responseData['user']['telephone'];
        String username = responseData['user']['username'];
        String currentUser = '$name $surname';

        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('email', usernameController.text);
        prefs.setString('password', passwordController.text);
        prefs.setString('token', token);
        prefs.setString('currentUser', currentUser);
        prefs.setString('telephone', telephone);
        prefs.setString('name', name);
        prefs.setString('surname', surname);
        prefs.setString('name', name);

        setState(() {
          errorMessage = '';
        });

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardOfFragments(
              token: token,
              apiUrl: apiUrl,
              currentUser: currentUser,
              email: email,
              telephone: telephone,
              username: username,
            ),
          ),
        );
      } else {
        setState(() {
          errorMessage = 'invalid_email_or_password'.tr;
        });
      }
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('login'.tr),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: usernameController,
                      decoration: InputDecoration(
                        labelText: 'username'.tr,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 16.0),
                    TextField(
                      controller: passwordController,
                      obscureText: !isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'passowrd'.tr,
                        border: OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 8.0),
                    Visibility(
                      visible: errorMessage.isNotEmpty,
                      child: Text(
                        errorMessage,
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.0),
                    Row(
                      children: [
                        Checkbox(
                          value: rememberMe,
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value ?? false;
                            });
                          },
                        ),
                        Text('Remember Me'), // Text for Remember Me
                      ],
                    ),
                    ElevatedButton(
                      onPressed: _login,
                      child: Text('login'.tr),
                    ),
                    SizedBox(height: 8.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (BuildContext context) {
                                return RegisterScreen();
                              }),
                            );
                          },
                          child: Text('register'.tr),
                        ),
                        TextButton(
                          onPressed: () {
                            // Şifremi Unuttum
                          },
                          child: Text('password_forget'.tr),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
