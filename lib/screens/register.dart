import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/widgets/button.dart';
import 'package:telefoncum/widgets/custom_app_bar.dart';
import 'package:telefoncum/widgets/input.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();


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
                        title: 'Kullanıcı adı',
                        icon: Icon(
                          Icons.person,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _usernameController,
                      ),
                      const SizedBox(height: 25.0),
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
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Ad',
                        icon: Icon(
                          Icons.person,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _usernameController,
                      ),
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Soyad',
                        icon: Icon(
                          Icons.person,
                          size: 20.0,
                          color: HexColor("000000"),
                        ),
                        controller: _usernameController,
                      ),
                      const SizedBox(height: 25.0),
                      CustomInput(
                        title: 'Telefon Numarası',
                        isSecure: false,
                        icon: Icon(
                          Icons.lock,
                          size: 20.0,
                          color: HexColor("#000000"),
                        ),
                        controller: _passwordController,
                      ),
                      const SizedBox(height: 5.0),
                      CustomButton(
                        text: "Kayıt Ol",
                        onClick: () {},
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
