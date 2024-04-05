import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/fragments/products_fragment.dart';
import 'package:telefoncum/fragments/profile_fragment.dart';
import 'package:telefoncum/fragments/sold_devices.dart';
import 'package:telefoncum/widgets/app_bar.dart';

class DashboardOfFragments extends StatefulWidget {
  @override
  _DashboardOfFragmentsState createState() => _DashboardOfFragmentsState();
}

class _DashboardOfFragmentsState extends State<DashboardOfFragments> {
  int _selectedIndex = 0;
  late List<Widget> _fragments;
  final authController = Get.put(AuthController());

  @override
  void initState() {
    super.initState();
    _fragments = [
      ProductsFragment(),
      SoldDevices(),
      ProfileFragment(),
    ];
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
    return Scaffold(
      appBar: CustomAppBar(
        title: "${formatName(authController.user!.name)} ${formatName(authController.user!.surname)}",
        backgroundColor: HexColor("#55a3e6"),
        canGoBack: false,
        actionButton: Row(
          children: [
            IconButton(onPressed: authController.logout, icon: const Icon(Icons.logout_outlined), color: Colors.white,)
          ],
        ),
      ),
      body: _fragments[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory, size: 30),
            label: 'Ürünler',
            backgroundColor: Colors.red,
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.phone,
              size: 30,
            ),
            label: 'Satılan Cihazlar',
            backgroundColor: Colors.red,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, size: 30),
            label: 'Profil',
            backgroundColor: Colors.red,
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}
