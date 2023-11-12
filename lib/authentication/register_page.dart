import 'package:flutter/material.dart';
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
        errorMessageUsername = 'Kullanıcı adı boş bırakılamaz';
      });
      _showErrorSnackBar('Kullanıcı adı boş bırakılamaz');
      return;
    } else {
      setState(() {
        errorMessageUsername = '';
      });
    }

    if (passwordController.text.isEmpty) {
      setState(() {
        errorMessagePassword = 'Şifre boş bırakılamaz';
      });
      _showErrorSnackBar('Şifre boş bırakılamaz');
      return;
    } else {
      setState(() {
        errorMessagePassword = '';
      });
    }

    if (emailController.text.isEmpty) {
      setState(() {
        errorMessageEmail = 'E-posta boş bırakılamaz';
      });
      _showErrorSnackBar('E-posta boş bırakılamaz');
      return;
    } else {
      setState(() {
        errorMessageEmail = '';
      });
    }

    if (nameController.text.isEmpty) {
      setState(() {
        errorMessageName = 'Ad boş bırakılamaz';
      });
      _showErrorSnackBar('Ad boş bırakılamaz');
      return;
    } else {
      setState(() {
        errorMessageName = '';
      });
    }

    if (surnameController.text.isEmpty) {
      setState(() {
        errorMessageSurname = 'Soyad boş bırakılamaz';
      });
      _showErrorSnackBar('Soyad boş bırakılamaz');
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
        print('Kayıt Başarılı');
        setState(() {
          successMessage = 'Kayıt başarıyla tamamlandı.';
        });
        _showSuccessSnackBar('Kayıt başarıyla tamamlandı');
      } else {
        print('Kayıt Başarısız: ${response.body}');
        setState(() {
          successMessage = '';
        });
        _showErrorSnackBar('Kayıt başarısız: ${response.body}');
      }
    } catch (e) {
      print('Hata oluştu: $e');
      setState(() {
        successMessage = '';
      });
      _showErrorSnackBar('Bir hata oluştu, lütfen tekrar deneyin');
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
        title: Text('Kayıt Ol'),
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
                          labelText: 'Kullanıcı Adı',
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
                          labelText: 'Şifre',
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
                          labelText: 'E-posta',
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
                          labelText: 'Ad',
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
                          labelText: 'Soyad',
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
                          labelText: 'Telefon',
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
                        child: Text('Kayıt Ol'),
                      ),
                      SizedBox(height: 8.0),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Zaten üye misiniz?'),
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
                            child: Text('Giriş Yap'),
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
