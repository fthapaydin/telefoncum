import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:telefoncum/fragments/products_fragment.dart';
import 'package:telefoncum/fragments/profile_fragment.dart';
import 'package:telefoncum/screens/add_product.dart';

class DashboardOfFragments extends StatefulWidget {
  final String token;
  final String currentUser;
  final String apiUrl;
  final String email;
  final String telephone;
  final String username;

  DashboardOfFragments(
      {required this.token,
      required this.currentUser,
      required this.apiUrl,
      required this.email,
      required this.telephone,
      required this.username,
});

  @override
  _DashboardOfFragmentsState createState() => _DashboardOfFragmentsState();
}

class _DashboardOfFragmentsState extends State<DashboardOfFragments> {
  int _selectedIndex = 0;
  late List<Widget> _fragments;
  @override
  void initState() {
    super.initState();
    _fragments = [
      ProductsFragment(
        token: widget.token,
        apiUrl: widget.apiUrl,
      ),
      NewProductFragment(
        token: widget.token,
        apiUrl: widget.apiUrl,
      ),
      ProfileFragment(
        currentUser: widget.currentUser,
        email: widget.email,
        telephone: widget.telephone,
        username: widget.username,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: Text('${widget.currentUser}'),
      ),
      body: _fragments[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory, size: 30),
            label: 'products'.tr,
            backgroundColor: Colors.red,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add, size: 30, color: Colors.white),
            label: 'add_new_product'.tr,
            backgroundColor: Colors.red,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, size: 30),
            label: 'profil'.tr,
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
