
import 'dart:convert';

import 'package:flutter/material.dart';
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
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _checkLoggedIn();
  }

  Future<void> _checkLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token != null) {
      // If a token is present, the user is already logged in.
      // Navigate to the DashboardOfFragments screen.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardOfFragments(
            token: token,
            username: prefs.getString('email') ?? '',
            currentUser: '',
          ),
        ),
      );
    }
  }

  Future<void> _login() async {
    final String apiUrl = 'https://alikvkli.dev/api/oauth/login';
    final Map<String, String> data = {
      'username': usernameController.text,
      'password': passwordController.text,
    };

    try {
      final http.Response response = await http.post(
        Uri.parse(apiUrl),
        body: data,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final String token = responseData['token'];
        final String name = responseData['user']['name'];
        final String surname = responseData['user']['surname'];

        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('email', usernameController.text);
        prefs.setString('password', passwordController.text);
        prefs.setString('token', token);

        setState(() {
          errorMessage = '';
        });

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardOfFragments(
              token: token,
              username: usernameController.text,
              currentUser: '$name $surname',
            ),
          ),
        );
      } else {
        print('Giriş Başarısız: ${response.body}');
        setState(() {
          errorMessage = 'Kullanıcı adı veya şifre hatalı';
        });
      }
    } catch (e) {
      print('Hata oluştu: $e');
      setState(() {
        errorMessage = 'Bir hata oluştu, lütfen tekrar deneyin';
      });
    }
  }


 
 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Giriş Yap'),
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
                        labelText: 'Kullanıcı Adı',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 16.0),
                    TextField(
                      controller: passwordController,
                      obscureText: !isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'Şifre',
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
                    ElevatedButton(
                      onPressed: _login,
                      child: Text('Giriş Yap'),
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
                          child: Text('Yeni Kullanıcı Kaydı'),
                        ),
                        TextButton(
                          onPressed: () {
                            // Şifremi Unuttum
                          },
                          child: Text('Şifrenizi mi unuttunuz?'),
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