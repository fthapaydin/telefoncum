import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/screens/login/login.dart';
import 'package:telefoncum/widgets/app_bar.dart';
import 'package:telefoncum/widgets/button.dart';
import 'package:telefoncum/widgets/input.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _authController = Get.put(AuthController());

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _phoneController.text = '+90';
  }

  void handleRegister() async {
    if (_emailController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _nameController.text.isEmpty ||
        _surnameController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.deepOrange,
          dismissDirection: DismissDirection.up,
          behavior: SnackBarBehavior.floating,
          content: Text(
              "Email, Kullanıcı adı, Şifre, Ad, Soyad ve Telefon numarasını giriniz."),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (!_emailController.text.isEmail) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.deepOrange,
          dismissDirection: DismissDirection.up,
          behavior: SnackBarBehavior.floating,
          content:
              Text("Lütfen doğru formata sahip bir e-mail adresi giriniz."),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.deepOrange,
          dismissDirection: DismissDirection.up,
          behavior: SnackBarBehavior.floating,
          content:
              Text("Şifreler uyuşmuyor. Lütfen aynı şifreyi girdiğinizden emin olun."),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (!_phoneController.text.isPhoneNumber) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.deepOrange,
          dismissDirection: DismissDirection.up,
          behavior: SnackBarBehavior.floating,
          content: Text(
            "Lütfen doğru formata sahip bir telefon numarası giriniz.",
          ),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    await _authController
        .register(
      _emailController.text,
      _usernameController.text,
      _passwordController.text,
      _nameController.text,
      _surnameController.text,
      _phoneController.text,
      context,
    )
        .then((result) {
      if (result['operation']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            dismissDirection: DismissDirection.up,
            behavior: SnackBarBehavior.floating,
            content: Text(result['message']),
            duration: const Duration(seconds: 3),
          ),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => LoginScreen(
              initialUsername: _usernameController.text,
            ),
          ),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            dismissDirection: DismissDirection.up,
            behavior: SnackBarBehavior.floating,
            content: Text(result['message']),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(
        title: "",
        canGoBack: true,
      ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Stack(
            children: [
              Container(
                height: double.infinity,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      HexColor("#55a3e6"),
                      HexColor("#6cd4ff"),
                      HexColor("#8ae0ff"),
                      HexColor("#7ac7e1"),
                    ],
                    stops: const [0.1, 0.4, 0.7, 0.9],
                  ),
                ),
              ),
              Container(
                height: double.infinity,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40.0,
                    vertical: 60.0,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Kayıt Ol',
                        style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'OpenSans',
                            fontSize: 25.0,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Email*',
                        icon: Icon(
                          Icons.person,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _emailController,
                      ),
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Kullanıcı adı*',
                        icon: Icon(
                          Icons.person,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _usernameController,
                      ),
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Şifre*',
                        isSecure: true,
                        icon: Icon(
                          Icons.lock,
                          size: 20.0,
                          color: HexColor("#000000"),
                        ),
                        controller: _passwordController,
                      ),
                      const SizedBox(height: 25.0,),
                      CustomInput(
                        title: 'Şifre Onay*',
                        isSecure: true,
                        icon: Icon(
                          Icons.lock,
                          size: 20.0,
                          color: HexColor("#000000"),
                        ),
                        controller: _confirmPasswordController,
                      ),
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Ad*',
                        icon: Icon(
                          Icons.person,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _nameController,
                      ),
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Soyad*',
                        icon: Icon(
                          Icons.person,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _surnameController,
                      ),
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Telefon Numarası*',
                        isPhone: true,
                        isSecure: false,
                        icon: Icon(
                          Icons.phone,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _phoneController,
                      ),
                      const SizedBox(height: 5.0),
                      CustomButton(
                        text: "Kayıt Ol",
                        onClick: handleRegister,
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
