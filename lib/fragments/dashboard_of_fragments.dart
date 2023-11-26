import 'package:flutter/material.dart';
import 'package:telefoncum/fragments/products_fragment.dart';
import 'package:telefoncum/fragments/profile_fragment.dart';
import 'package:telefoncum/fragments/repairs_fragment.dart';
import 'package:telefoncum/screens/add_product.dart';

class DashboardOfFragments extends StatefulWidget {
  final String token;
  final String username;
  final String currentUser;

  DashboardOfFragments({
    required this.token,
    required this.username,
    required this.currentUser,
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
      ProductsFragment(token: widget.token),
      RepairsFragment(),
      NewProductFragment(
        token: widget.token,
      ),
      ProfileFragment(),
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
            label: 'Ürünlerim',
            backgroundColor: Colors.red,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build, size: 30),
            label: 'Tamir İşlemleri',
            backgroundColor: Colors.red,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add, size: 30, color: Colors.white),
            label: 'Yeni Ürün Ekle',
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
