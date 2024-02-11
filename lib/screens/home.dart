import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/screens/login.dart';
import 'package:telefoncum/screens/register.dart';
import 'package:telefoncum/screens/tabs/main.dart';
import 'package:telefoncum/screens/tabs/settings.dart';
import 'package:telefoncum/widgets/custom_app_bar.dart';
import 'package:telefoncum/widgets/custom_bottom_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final AuthController _authController = Get.put(AuthController());

  int _activeTab = 0;
  final List<TabItem> _tabs = [
    TabItem(
      title: "Telefonlar",
      content: MainTab(),
      icon: const Icon(Icons.phone_iphone),
    ),
    TabItem(
      title: "Profil",
      content: const SettingsTab(),
      icon: const Icon(Icons.person_pin),
    )
  ];

  void changeTab(int tabId) {
    setState(() {
      _activeTab = tabId;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: CustomAppBar(
          canGoBack: false,
          backgroundColor: HexColor("#55a3e6"),
          title: "",
          actionButton: _buildMoreActionSection(),
        ),
        body: Container(
          decoration: BoxDecoration(color: Colors.grey[200]),
          child: SafeArea(child: _tabs[_activeTab].content),
        ),
        bottomNavigationBar: CustomBottomBar(
          activeTab: _activeTab,
          changeTab: changeTab,
          tabs: _tabs,
        ),
      ),
    );
  }

  Widget _buildMoreActionSection() {
    return Align(
      alignment: Alignment.center,
      child: Transform.translate(
        offset: const Offset(-8, 0),
        child: Padding(
          padding: const EdgeInsets.all(0.0),
          child: IconButton(
            style: const ButtonStyle(
              backgroundColor:
                  MaterialStatePropertyAll<Color>(Colors.transparent),
            ),
            onPressed: () async {
              _authController.logout().then((result) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                );
              });
            },
            icon: const Icon(
              Icons.logout_outlined,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
