import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/authentication/register_page.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/fragments/dashboard_of_fragments.dart';
import 'package:telefoncum/widgets/app_bar.dart';
import 'package:telefoncum/widgets/button.dart';
import 'package:telefoncum/widgets/input.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthController _authController = AuthController();

  void checkLogin() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          dismissDirection: DismissDirection.up,
          behavior: SnackBarBehavior.floating,
          content: Text("Lütfen kullanıcı adı ve şifrenizi giriniz."),
          duration: Duration(seconds: 3),
        ),
      );

      return;
    }

    await _authController
        .login(_usernameController.text, _passwordController.text, context)
        .then((result) {
      if (result['operation']) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) =>  DashboardOfFragments(),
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
        canGoBack: false,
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
                      horizontal: 40.0, vertical: 120.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Giriş Yap',
                        style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'OpenSans',
                            fontSize: 30.0,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 30.0),
                      CustomInput(
                        title: 'Kullanıcı adı',
                        icon: Icon(
                          Icons.person,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _usernameController,
                      ),
                      const SizedBox(height: 30.0),
                      CustomInput(
                        title: 'Şifre',
                        isSecure: true,
                        icon: Icon(
                          Icons.lock,
                          size: 20.0,
                          color: HexColor("#000000"),
                        ),
                        controller: _passwordController,
                      ),
                      const SizedBox(height: 5.0),
                      _buildForgotPassword(),
                      CustomButton(
                        text: "Giriş Yap",
                        onClick: checkLogin,
                      ),
                      _buildSignUp(context)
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

  Widget _buildForgotPassword() {
    return Container(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => {},
        child: const Text(
          'Şifremi unuttum!',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'OpenSans',
          ),
        ),
      ),
    );
  }

  Widget _buildSignUp(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(side: BorderSide.none),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>  RegisterScreen(),
          ),
        );
      },
      child: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: 'Kayıt Ol',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}