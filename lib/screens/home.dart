import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/constants/config.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/screens/product/product_add.dart';
import 'package:telefoncum/screens/product/product_list.dart';
import 'package:telefoncum/screens/product/product_sold.dart';
import 'package:telefoncum/screens/profile/profile.dart';
import 'package:telefoncum/widgets/app_bar.dart';
import 'package:telefoncum/widgets/bottom_bar.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  int _activeTab = 0;

  final authController = Get.put(AuthController());

  final List<TabItem> _tabs = [
    TabItem(
      title: "Cihazlar",
      content: const ProductListScren(),
      icon: const Icon(Icons.store_mall_directory_outlined),
    ),
    TabItem(
      title: "Satılan Cihazlar",
      content: const ProductSoldScren(),
      icon: const Icon(Icons.mobile_friendly_sharp),
    ),
    TabItem(
      title: "Profil",
      content: const ProfileScreen(),
      icon: const Icon(Icons.person),
    )
  ];

  // final List<BottomNavigationBarItem> _tabs = const [
  //   BottomNavigationBarItem(
  //     icon: Icon(Icons.inventory, size: 30),
  //     label: 'Ürünler',
  //     backgroundColor: Colors.red,
  //   ),
  //   BottomNavigationBarItem(
  //     icon: Icon(
  //       Icons.phone,
  //       size: 30,
  //     ),
  //     label: 'Satılan Cihazlar',
  //     backgroundColor: Colors.red,
  //   ),
  //   BottomNavigationBarItem(
  //     icon: Icon(Icons.person, size: 30),
  //     label: 'Profil',
  //     backgroundColor: Colors.red,
  //   ),
  // ];

  void changeTab(int tabId) {
    setState(() {
      _activeTab = tabId;
    });
  }

  static String formatName(String text) {
    String formattedName = '';
    if (text.isNotEmpty) {
      formattedName += text[0].toUpperCase() + text.substring(1).toLowerCase();
    }
    return formattedName;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: CustomAppBar(
          title:
              "${formatName(authController.user!.name)} ${formatName(authController.user!.surname)}",
          backgroundColor: ConfigConstant.primaryColor,
          canGoBack: false,
          actionButton: Row(
            children: [
              IconButton(
                onPressed: authController.logout,
                icon: const Icon(Icons.logout_outlined),
                color: Colors.white,
              )
            ],
          ),
        ),
        body: SafeArea(
          child: _tabs[_activeTab].content,
        ),
        floatingActionButton: _activeTab == 0
            ? SpeedDial(
                child: Icon(Icons.add),
                onPress: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProductAddScreen(),
                    ),
                  );
                },
                backgroundColor: ConfigConstant.primaryColor,
                foregroundColor: Colors.white,
                overlayColor: Colors.black,
                overlayOpacity: 0.5,
              )
            : null,
        bottomNavigationBar: CustomBottomBar(
          tabs: _tabs,
          activeTab: _activeTab,
          changeTab: changeTab,
        ),
      ),
    );
  }
}
