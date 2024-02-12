import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:telefoncum/authentication/login_page.dart';


class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController telephoneController = TextEditingController();

  bool isPasswordVisible = false;
  String errorMessageUsername = '';
  String errorMessagePassword = '';
  String errorMessageEmail = '';
  String errorMessageName = '';
  String errorMessageSurname = '';
  String errorMessageTelephone = '';
  String successMessage = '';

  Future<void> _register() async {
    final String apiUrl = 'https://alikvkli.dev/api/oauth/register';

    final Map<String, String> data = {
      'username': usernameController.text,
      'password': passwordController.text,
      'email': emailController.text,
      'name': nameController.text,
      'surname': surnameController.text,
      'telephone': telephoneController.text,
    };

    // Form doğrulama
    if (usernameController.text.isEmpty) {
      setState(() {
        errorMessageUsername = 'username_required'.tr;
      });
      _showErrorSnackBar('username_required'.tr);
      return;
    } else {
      setState(() {
        errorMessageUsername = '';
      });
    }

    if (passwordController.text.isEmpty) {
      setState(() {
        errorMessagePassword = 'password_required';
      });
      _showErrorSnackBar('password_required');
      return;
    } else {
      setState(() {
        errorMessagePassword = '';
      });
    }

    if (emailController.text.isEmpty) {
      setState(() {
        errorMessageEmail = 'email_required';
      });
      _showErrorSnackBar('emai_required');
      return;
    } else {
      setState(() {
        errorMessageEmail = '';
      });
    }

    if (nameController.text.isEmpty) {
      setState(() {
        errorMessageName = 'name_required';
      });
      _showErrorSnackBar('name_required');
      return;
    } else {
      setState(() {
        errorMessageName = '';
      });
    }

    if (surnameController.text.isEmpty) {
      setState(() {
        errorMessageSurname = 'surname_required';
      });
      _showErrorSnackBar('surname_required');
      return;
    } else {
      setState(() {
        errorMessageSurname = '';
      });
    }
/*
    // Telefon numarası doğrulama
    RegExp phoneRegExp = RegExp(r'^\([5]\d{2}\)-\d{3}-\d{2}-\d{2}$');
    if (!phoneRegExp.hasMatch(telephoneController.text)) {
      setState(() {
        errorMessageTelephone = 'Geçerli bir telefon numarası giriniz';
      });
      _showErrorSnackBar('Geçerli bir telefon numarası giriniz');
      return;
    } else {
      setState(() {
        errorMessageTelephone = '';
      });
    }
    */

    try {
      final http.Response response = await http.post(
        Uri.parse(apiUrl),
        body: data,
      );

      if (response.statusCode == 200) {
        setState(() {
          successMessage = 'register_success.';
        });
        _showSuccessSnackBar('register_success');
      } else {
        setState(() {
          successMessage = '';
        });
        _showErrorSnackBar('Kayıt başarısız: ${response.body}');
      }
    } catch (e) {
      
      _showErrorSnackBar('error'.tr);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('register'.tr),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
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
                          errorText: errorMessageUsername,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            setState(() {
                              errorMessageUsername = '';
                            });
                          }
                        },
                      ),
                      SizedBox(height: 16.0),
                      TextField(
                        controller: passwordController,
                        obscureText: !isPasswordVisible,
                        decoration: InputDecoration(
                          labelText: 'password'.tr,
                          errorText: errorMessagePassword,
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
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            setState(() {
                              errorMessagePassword = '';
                            });
                          }
                        },
                      ),
                      SizedBox(height: 16.0),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: 'email'.tr,
                          errorText: errorMessageEmail,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            setState(() {
                              errorMessageEmail = '';
                            });
                          }
                        },
                      ),
                      SizedBox(height: 16.0),
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'name'.tr,
                          errorText: errorMessageName,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            setState(() {
                              errorMessageName = '';
                            });
                          }
                        },
                      ),
                      SizedBox(height: 16.0),
                      TextField(
                        controller: surnameController,
                        decoration: InputDecoration(
                          labelText: 'surname'.tr,
                          errorText: errorMessageSurname,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            setState(() {
                              errorMessageSurname = '';
                            });
                          }
                        },
                      ),
                      SizedBox(height: 16.0),
                      TextField(
                        controller: telephoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'phone'.tr,
                          errorText: errorMessageTelephone,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            setState(() {
                              errorMessageTelephone = '';
                            });
                          }
                        },
                      ),
                      SizedBox(height: 16.0),
                      Visibility(
                        visible: successMessage.isNotEmpty,
                        child: Text(
                          successMessage,
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.0),
                      ElevatedButton(
                        onPressed: _register,
                        child: Text('register'.tr),
                      ),
                      SizedBox(height: 8.0),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('zaten_kayitlimisin'.tr),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (BuildContext context) {
                                  return LoginScreen();
                                }),
                              );
                            },
                            child: Text('login'.tr),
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
      ),
    );
  }
}
